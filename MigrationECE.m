classdef MigrationECE < EAST2IMAS
    properties
        %% diagnostic description
        md_shotno = 75809;
        md_line_first_point  = [1.5412  0.0113];
        md_line_second_point = [2.2851 -0.0160];
        md_channels = 1:48;
        md_frequencies = [105.1:2:167.1 106:2:120  97:1:104]*1e9; %[Hz]
        md_harmonic = 2; %'X2'
        md_if_bandwidth = [];
        %% MDS
        mds_hrs_name_pattern = 'hrs%02ih';
        mds_hrs_tree_name = 'east_1';
        %% raw signal
        hrs_raw = [];
        %% Te profile
        hrs_profile = [];
    end
    
    methods 
        function self = MigrationECE(shotno)
            self@EAST2IMAS(shotno);
            self.code_provider = 'Xiang LIU@ASIPP';
            self.code_name = 'EAST2IMAS-ECE';
            self.code_version = 'v0.1.1';
            self.code_comment = 'This code is used to migrate ECE data from EAST MDS Server to the IMAS database';
            self.ids_set_name('ece');
        end
        
        function set_diagnostic_description(self, varargin)
            %% check arguments
            Args.ShotNo = [];
            Args.LineFirstPoint = [];
            Args.LineSecondPoint = [];
            Args.Channels = [];
            Args.Frequencies = [];
            Args.Harmonic = 2; %'X2'
            Args.IFBandWidth = [];
            
            Args = parseArgs(varargin, Args);
            if isempty(Args.ShotNo) || ...
                isempty(Args.Channels) || ...
                isempty(Args.Frequencies)
                warning('Empty ECE Diagnostic Description!')
            end
            %% set properties
            self.md_shotno = Args.ShotNo;
            if ~isempty(Args.LineFirstPoint)
                self.md_line_first_point = Args.LineFirstPoint;
            end
            if ~isempty(Args.LineSecondPoint)
                self.md_line_second_point = Args.LineSecondPoint;
            end
            self.md_channels = Args.Channels;
            self.md_frequencies = Args.Frequencies;
            self.md_harmonic = Args.Harmonic;
            self.md_if_bandwidth = Args.IFBandWidth;
        end
        
        function mdsread_raw(self)
            self.hrs_raw = signal(self.shotno);
            self.hrs_raw.treename = self.mds_hrs_tree_name;
            self.hrs_raw.sigreadbunch(...
                self.mds_hrs_name_pattern, ...
                self.md_channels);
        end
        
        function mdsread_profile(self)
            self.hrs_profile = profile(self.shotno, 'hrs');
            self.hrs_profile.loadbymds([], ...
                'ChannelList', self.md_channels, ...
                'FrequencyList', self.md_frequencies*1e-9); %GHz
        end
        
        function write_diagnostic_description(self, database_name, varargin)
            %% init ids
            self.ids_init();
            %% fill ids data
            self.ids.line_of_sight.first_point.r = self.md_line_first_point(1);
            self.ids.line_of_sight.first_point.z = self.md_line_first_point(2);
            self.ids.line_of_sight.second_point.r = self.md_line_second_point(1);
            self.ids.line_of_sight.second_point.z = self.md_line_second_point(2);
            self.ids.channel = ids_allocate(self.ids_name, 'channel', max(self.md_channels));
            for i=1:length(self.ids.channel)
                ind = find(self.md_channels == i, 1);
                if isempty(ind)
                    continue
                end
                self.ids.channel{i}.name = num2str(i, self.mds_hrs_name_pattern);
                self.ids.channel{i}.identifier = num2str(i);
                self.ids.channel{i}.frequency.data = self.md_frequencies(ind);
                self.ids.channel{i}.harmonic.data = self.md_harmonic;
                if isempty(self.md_if_bandwidth)
                    continue
                end
                if length(self.md_if_bandwidth) == 1
                    self.ids.channel{i}.if_bandwidth = self.md_if_bandwidth;
                    continue
                end
                self.ids.channel{i}.if_bandwidth = self.md_if_bandwidth(ind);
            end
            %% open imasdb and write ids
            for i=1:length(varargin)
                if ischar(varargin{i})
                    varargin{i} = lower(varargin{i});
                end
            end
            [~, ind] = haselement(varargin, 'shotno');
            if isempty(ind)
                [~, ind] = haselement(varargin, 'sn');
            end
            if isempty(ind)
                varargin{end+1} = 'ShotNo';
                varargin{end+1} = self.md_shotno;
            else
                varargin{ind+1} = self.md_shotno;
            end
            self.imasdb_open(database_name, varargin{:})
            self.imasdb_write();
            %% close imasdb
            self.imasdb_close();
        end
        
        function ids_fill(self)
            %% check data
            assert(~isempty(self.hrs_raw), 'ECE raw data is empty!');
            time = self.hrs_raw.time;
            %% init ids
            self.ids_init();
            %% fill ids data
            is_homogeneous_time = self.is_homogeneous_time(time);
            self.ids.ids_properties.homogeneous_time = double(is_homogeneous_time);
            self.ids.time = time;
            self.ids.channel = ids_allocate(self.ids_name, 'channel', max(self.md_channels));
            for i=1:length(self.ids.channel)
                ind = find(self.md_channels == i, 1);
                if isempty(ind)
                    continue
                end
                
                self.ids.channel{i}.name = num2str(i, self.mds_hrs_name_pattern);
                self.ids.channel{i}.identifier = num2str(i);             
                
                if ~is_homogeneous_time
                    self.ids.channel{i}.t_e_voltage.time = time;
                end
                
                self.ids.channel{i}.t_e_voltage.data = self.hrs_raw.data(ind,:);
            end    
        end       
    end
end



