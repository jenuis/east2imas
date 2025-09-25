classdef IMASDB < handle
    %% IMASDB class is used to perform IO operations for IMAS based databases.
    %     by Xiang LIU@ASIPP
    %     email: xliu@ipp.ac.cn
    properties(Access=protected)
        %% code info
        code_provider = 'Xiang LIU@ASIPP';
        code_name = 'imasdb-matlab';
        code_version = 'v0.1.3';
        code_comment = 'Encapsulated class to access IMAS databases using MATLAB!';
        %% dependencies
        lib_names = {...
            'IMAS',...
            'matlab-utils',...
            'east-mdslab',...
            };
        lib_repo_urls = {...
            'https://git.iter.org/projects/IMAS',...
            'https://github.com/jenuis/matlab-utils',...
            'https://github.com/jenuis/east-mdslab',...
            };
        lib_check_files = {...
            'imas_create_env', ...
            'addpath_matutil', ...
            'addpath_mdslab', ...
            };
        %% IMAS
        ctx = [];
        ids_name = '';
    end
    
    properties
        %% IMAS
        shotno
        ids = [];
    end
    
    methods(Access=protected)        
        function check_dependencies(self)
            for i=1:length(self.lib_names)
                name = self.lib_names{i};
                check_file = self.lib_check_files{i};
                assert(exist(check_file, 'file'), ['Module "' name '" is not installed or loaded!'])
            end
            addpath_matutil();
        end
        
        function add_dependencies(self, lib_names, lib_repo_urls, lib_check_files)
            %% check arguments
            if ischar(lib_names)
                lib_names = {lib_names};
                lib_repo_urls = {lib_repo_urls};
                lib_check_files = {lib_check_files};
            end
            
            assert(length(lib_names)==length(lib_repo_urls) && length(lib_names)==length(lib_check_files), 'Arguments length mismatch!')
            assert(iscellstr(lib_names), '"lib_names" should be a cell string!')
            assert(iscellstr(lib_repo_urls), '"lib_repo_urls" should be a cell string!')
            assert(iscellstr(lib_check_files), '"lib_check_files" should be a cell string!')
            %% set properties
            len = length(lib_names);
            self.lib_names(end+1:end+len) = lib_names;
            self.lib_repo_urls(end+1:end+len) = lib_repo_urls;
            self.lib_check_files(end+1:end+len) = lib_check_files;
        end
    end
    
    methods(Static)
        function s = env_imas_home()
            %% Return $IMAS_HOME
            s = getenv('IMAS_HOME');
        end
        
        function s = env_user_name()
            %% Return $USER
            s = getenv('USER');
        end
        
        function s = env_user_home()
            %% Return $HOME
            s = fullfile(getenv('HOME'));
        end
        
        function s = env_imas_version()
            %% Return the first char of $IMAS_VERSION
            s = strsplit(getenv('IMAS_VERSION'), '.');
            s = s{1};
        end
        
        function s = imasdb_get_path_public()
            %% Return the full path of IMAS public database's root dir.
            s = fullfile(...
                IMASDB.env_imas_home,...
                'shared',...
                'imasdb');
        end
        
        function s = imasdb_get_path_user()
            %% Return the full path of IMAS user database's root dir.
            s = fullfile(...
                IMASDB.env_user_home,...
                'public',...
                'imasdb');
        end
        
        function flag = is_homogeneous_time(ids_or_time)
            %% flag = is_homogeneous_time(ids_or_time)
            
            if isstruct(ids_or_time)
                assert(isfield(ids_or_time, 'time'), '"ids" has no field "time"!')
                time = ids_or_time.time;
            else
                assert(isnumeric(ids_or_time), 'input should be an numerical array')
                time = ids_or_time;
            end
            
            if length(time) < 3
                flag = true;
                return
            end
            
            flag = length(uniquetol(diff(time)))==1;
        end
        
        function shotlist = get_all_shots(database_name, varargin)
            %% shotlist = get_all_shots(database_name, 'UsePublic', true)
            
            %% check arguments
            Args.UsePublic = 1;
            Args = parseArgs(varargin, Args, {'UsePublic'});
            %% get database path
            if Args.UsePublic
                base_dir = IMASDB.imasdb_get_path_public();
            else
                base_dir = IMASDB.imasdb_get_path_user();
            end
            
            db_path = fullfile(base_dir, database_name, IMASDB.env_imas_version, '0');
            disp(['Enumerating files under "' db_path '" ...'])
            %% get shots
            files = dir(fullfile(db_path, '*'));
            shotlist = [];
            for i=1:length(files)
                f = files(i);
                if f.isdir
                    continue
                end
                
                [~, name] = fileparts(f.name);
                name = name(1:end-4);
                s = strsplit(name, '_');
                shotlist(end+1) = str2double(s{end});
            end
            shotlist = unique(shotlist);
        end
    end
    
    methods
        function self = IMASDB(shotno, ids_name)
            %% Initialization function of IMASDB. "shotno" must be given.
            %     self = IMASDB(shotno)
            %     self = IMASDB(shotno, ids_name)
            
            self.shotno = shotno;
            if nargin == 2
                self.ids_set_name(ids_name);
            end
            %% load and check necessary repos
            addpath_mdslab('shotinfo');
            self.check_dependencies()
        end
                
        function ids_set_name(self, ids_name)
            %% Safely set property "ids_name", validation will be performed.
            %     self.ids_set_name(ids_name)
            
            ids_name = lower(ids_name);
            assert(haselement(IDS_list, ids_name), 'Invalid IDS name!');
            self.ids_name = ids_name;
        end
        
        function ids_name = ids_get_name(self)
            %% Return property "ids_name".
            ids_name = self.ids_name;
        end
        
        function ids_init(self)
            %% Initialize the ids, code and ids_properties information will be filled.
            %     self.ids_init()
            
            %% gen an ids
            self.ids = ids_gen(self.ids_name);
            %% fill ids.ids_properties
            self.ids.ids_properties.homogeneous_time = 0; % must be filled
            self.ids.ids_properties.provider = self.code_provider;
            self.ids.ids_properties.creation_date = char(datetime);
            self.ids.ids_properties.comment = self.code_comment;
            %% fill ids.code
            self.ids.code.commit = self.code_comment;
            self.ids.code.name = self.code_name;
            self.ids.code.version = self.code_version;
            
            self.ids.code.library = ids_allocate(self.ids_name, 'code/library', length(self.lib_names));
            for i=1:length(self.ids.code.library)
                self.ids.code.library{i}.name = self.lib_names{i};
                self.ids.code.library{i}.repository = self.lib_repo_urls{i};
            end
        end
        
        function ids_time_check(self)
            if isempty(self.ids.time) && self.ids.ids_properties.homogeneous_time == 0
                return
            end
            
            assert( self.is_homogeneous_time(self.ids) == logical(self.ids.ids_properties.homogeneous_time), ...
                '"self.ids.ids_properties.homogeneous_time" was wrongly set, please correct!')
        end
        
        function imasdb_open(self, database_name, varargin)
            %% Open an IMAS database file, create one if not found.
            %     self.imasdb_open(database_name, 'UsePublic', false, 'ShotNo', self.shotno, 'RunNo', 1) 
            
            %% check arguments
            Args.UsePublic = 0;
            Args.ShotNo = self.shotno;
            Args.RunNo = 1;
            Args = parseArgs(varargin, Args, {'UsePublic'});
            %% check if database has already been opened
            assert(isempty(self.ctx), "The database has already been opened!")
            %% get environment variables
            if Args.UsePublic
                user_name = 'public';
            else
                user_name = self.env_user_name();
            end
            
            imas_version = self.env_imas_version();
            %% create database
            ctx_tmp = -1;
            try
                ctx_tmp = imas_open_env('ids', Args.ShotNo, Args.RunNo, user_name, database_name, imas_version);
            catch
                ctx_tmp = imas_create_env('ids', Args.ShotNo, Args.RunNo, 0, 0, user_name, database_name, imas_version);
            end
            if ctx_tmp < 0
                error('Unable to open shot');
            end
            %% set property
            self.ctx = ctx_tmp;
        end
        
        function imasdb_write(self, varargin)
            %% Write the full ids into the IMAS database file.
            % self.imasdb_write(Occurrence=0)
            
            %% check arguments
            assert(~isempty(self.ctx), 'Please open a database file first!')
            assert(~isempty(self.ids_name), 'Property "ids_name" is empty!')
            assert(~isempty(self.ids), 'Property "ids" is empty!')
            self.ids_time_check();
            
            Args.Occurrence = 0;
            Args = parseArgs(varargin, Args);
            %% write
            ids_put(self.ctx, self.ids_name, Args.Occurrence, self.ids);
        end
        
        function imasdb_read(self, varargin)
            %% Read the IMAS database file and override self.ids. If "Time" is given, a slice will be read.
            %     self.imasdb_read('Occurrence', occurrence, 'Time', [], 'InterpMethod', 1)
            
            %% check arguments
            Args.IdsPath = self.ids_name;
            Args.Time = [];
            Args.InterpMethod = 1; % 1: 'CLOSEST_SAMPLE'
            Args.Occurrence = 0;
            Args = parseArgs(varargin, Args);
            
            assert(~isempty(self.ctx), 'Please open a database file first!')
            assert(~isempty(self.ids_name), 'Argument "IdsPath" is empty or property "ids_name" is empty!')
            %% read
            if isempty(Args.Time)
                self.ids = ids_get(self.ctx, Args.IdsPath, Args.Occurrence);
                return
            end
            self.ids = ids_get_slice(self.ctx, Args.IdsPath, Args.Occurrence, Args.Time, Args.InterpMethod);
        end
        
        function imasdb_close(self)
            %% Close the IMAS database file.
            imas_close(self.ctx);
            self.ctx = [];
        end                
    end
end



