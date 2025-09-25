classdef MigrationRefl < EAST2IMAS
    %% TODO: check homogeneous_time
    properties
        %% diagnostic description
        md_shotno = 71320;
        md_channels = 1;
        md_line_first_point_r  = 2.4;
        md_line_first_point_z  = 0.03;
        md_line_second_point_r = 2.38;
        md_line_second_point_z = 0.03;
        %% refl data
        refl_sig = [];
        refl_name = 'fast-sweeping reflectometry at J port'
    end
    
    methods
        function self = MigrationRefl(shotno)
            self@EAST2IMAS(shotno);
            self.code_provider = 'Kaixuan Ye@ASIPP';
            self.code_name = 'EAST2IMAS-Refl';
            self.code_version = 'v0.1.1';
            self.code_comment = 'This code is used to migrate profile reflectometry data from EAST MDS Server to the IMAS database';
            self.ids_name = 'reflectometer_profile';
        end
        
        function set_diagnostic_description(self, varargin)
            %% check arguments
            Args.ShotNo = [];
            Args.LineFirstPointR = [];
            Args.LineFirstPointZ = [];
            Args.LineSecondPointR = [];
            Args.LineSecondPointZ = [];
            Args.Channels = [];
            
            Args = parseArgs(varargin, Args);
            if isempty(Args.ShotNo) || ...
                    isempty(Args.LineFirstPointR) || ...
                    isempty(Args.LineFirstPointZ) || ...
                    isempty(Args.LineSecondPointR) || ...
                    isempty(Args.LineSecondPointZ) ||...
                    isempty(Args.Channels)
                warning('Empty Refl Diagnostic Description!')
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
            
        end
        
        function mdsrefl(self)
            mdsconnect('202.127.204.42');
            mdsopen('ReflJ_EAST',self.shotno);
            name = ['_sig=','\ne_ReflJ'];
            self.refl_sig.ne = mdsvalue(name);
            name = ['_sig=','\R_ReflJ'];
            self.refl_sig.R = mdsvalue(name);
            name = ['_sig=','\Z_ReflJ'];
            self.refl_sig.Z = mdsvalue(name);
            self.refl_sig.time = mdsvalue('dim_of(_sig)');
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
                self.ids.channel{i}.name = self.refl_name;
                self.ids.channel{i}.identifier = num2str(i);
                self.ids.channel{i}.mode = 'X';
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
            assert(~isempty(self.refl_sig), 'REFL data is empty!');
            %% init ids
            self.ids_init();
            %% fill ids data
            time = self.refl_sig.time;
            is_homogeneous_time = self.is_homogeneous_time(time);
            self.ids.ids_properties.homogeneous_time = double(is_homogeneous_time);
            self.ids.time = time;
            self.ids.n_e.time = time;
            self.ids.n_e.data = self.refl_sig.ne;
            self.ids.position.r = self.refl_sig.R;
            self.ids.position.z = self.refl_sig.Z;
            self.ids.channel = ids_allocate(self.ids_name, 'channel', max(self.md_channels));
            for i=1:length(self.ids.channel)
                ind = find(self.md_channels == i, 1);
                if isempty(ind)
                    continue
                end                 
                self.ids.channel{i}.name = self.refl_name;
                self.ids.channel{i}.identifier = num2str(i);
                self.ids.channel{i}.mode = 'X';
                self.ids.channel{i}.line_of_sight.first_point.r = self.md_line_first_point_r(ind);
                self.ids.channel{i}.line_of_sight.first_point.z = self.md_line_first_point_z(ind);
                self.ids.channel{i}.line_of_sight.second_point.r = self.md_line_second_point_r(ind);
                self.ids.channel{i}.line_of_sight.second_point.z = self.md_line_second_point_z(ind);
            end
        end
            
    end
end
    
    
    
