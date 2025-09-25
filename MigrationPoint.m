classdef MigrationPoint < EAST2IMAS
    properties
        %% diagnostic description
        md_shotno = 71320;
        md_channels = 1:11;
        md_line_first_point_r  = ones(1,11)*1.2;
        md_line_first_point_z  = 0.425:-0.085:-0.425;
        md_line_second_point_r = ones(1,11)*2.4;
        md_line_second_point_z = 0.425:-0.085:-0.425;
        md_wave_length = 432e-6; % [m]
        md_phase_to_density = 0.5e19/(2*pi); %[m^-2rad^-1]
        %% MDS
        mds_point_name_pattern = 'point_n%i';
        mds_point_tree_name = 'east_1';
        %% point data
        point_sig = [];
    end
    
    methods
        function self = MigrationPoint(shotno)
            self@EAST2IMAS(shotno);
            self.code_provider = 'ShouXin Wang@ASIPP';
            self.code_name = 'EAST2IMAS-Point';
            self.code_version = 'v0.1.1';
            self.code_comment = 'This code is used to migrate Point data from EAST MDS Server to the IMAS database';
            self.ids_set_name('interferometer');
        end
        
        function set_diagnostic_description(self, varargin)
            %% check arguments
            Args.ShotNo = [];
            Args.LineFirstPointR = [];
            Args.LineFirstPointZ = [];
            Args.LineSecondPointR = [];
            Args.LineSecondPointZ = [];
            Args.Channels = [];
            Args.WaveLength = [];
            Args.PhaseToDensity = [];
            
            Args = parseArgs(varargin, Args);
            if isempty(Args.ShotNo) || ...
                isempty(Args.Channels) || ...
                isempty(Args.LineFirstPointR) || ...
                isempty(Args.LineFirstPointZ) || ...
                isempty(Args.LineSecondPointR) || ...
                isempty(Args.LineSecondPointZ) || ...
                isempty(Args.WaveLength)
                warning('Empty POINT Diagnostic Description!')
            end
            assert(length(Args.LineFirstPointR) == length(Args.Channels), 'The length of Args.LineFirstPointR different not equal channel No.!')
            assert(length(Args.LineFirstPointZ) == length(Args.Channels), 'The length of Args.LineFirstPointZ different not equal channel No.!')
            assert(length(Args.LineSecondPointR) == length(Args.Channels), 'The length of Args.LineSecondPointR different not equal channel No.!')
            assert(length(Args.LineSecondPointZ) == length(Args.Channels), 'The length of Args.LineSecondPointZ different not equal channel No.!')
            %% set properties
            self.md_shotno = Args.ShotNo;
            self.md_line_first_point_r = Args.LineFirstPointR;
            self.md_line_first_point_z = Args.LineFirstPointZ;
            self.md_line_second_point_r = Args.LineSecondPointR;
            self.md_line_second_point_z = Args.LineSecondPointZ;
            self.md_channels = Args.Channels;
            self.md_wave_length = Args.WaveLength;
            self.md_phase_to_density = Args.PhaseToDensity;
        end
        
        function mdsread(self)
            self.point_sig = signal(self.shotno);
            self.point_sig.treename = self.mds_point_tree_name;
            self.point_sig.sigreadbunch(...
                self.mds_point_name_pattern, ...
                self.md_channels);
        end
                        
        function write_diagnostic_description(self, database_name, varargin)
            %% init ids
            self.ids_init();
            %% fill ids data
            self.ids.channel = ids_allocate(self.ids_name, 'channel', max(self.md_channels));
            for i=1:length(self.ids.channel)
                ind = find(self.md_channels == i, 1);
                if isempty(ind)
                    continue
                end
                
                self.ids.channel{i}.name = num2str(i, self.mds_point_name_pattern);
                self.ids.channel{i}.identifier = num2str(i);
                self.ids.channel{i}.wavelength = ids_allocate('interferometer', 'channel/wavelength',1);
                self.ids.channel{i}.wavelength{1}.value = self.md_wave_length;
                self.ids.channel{i}.wavelength{1}.phase_to_n_e_line = self.md_phase_to_density;
                
                self.ids.channel{i}.line_of_sight.first_point.r = self.md_line_first_point_r(ind);
                self.ids.channel{i}.line_of_sight.first_point.z = self.md_line_first_point_z(ind);
                self.ids.channel{i}.line_of_sight.second_point.r = self.md_line_second_point_r(ind);
                self.ids.channel{i}.line_of_sight.second_point.z = self.md_line_second_point_z(ind);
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
            assert(~isempty(self.point_sig), 'POINT data is empty!');
            %% init ids
            self.ids_init();
            %% fill ids data
            time = self.point_sig.time;
            is_homogeneous_time = self.is_homogeneous_time(time);
            self.ids.ids_properties.homogeneous_time = double(is_homogeneous_time);
            self.ids.time = time;
            self.ids.channel = ids_allocate(self.ids_name, 'channel', max(self.md_channels));
            for i=1:length(self.ids.channel)
                ind = find(self.md_channels == i, 1);
                if isempty(ind)
                    continue
                end
                
                self.ids.channel{i}.name = num2str(i, self.mds_point_name_pattern);
                self.ids.channel{i}.identifier = num2str(i);             
                self.ids.channel{i}.n_e_line.data = self.point_sig.data(ind,:);
                
                if ~is_homogeneous_time
                    self.ids.channel{i}.n_e_line.time = time;
                end
            end    
        end
                
    end
end



