classdef IMASUtils < handle
    %% A collection of functions to manipulate the IMAS database
    methods(Static)
        function db_info = gen_db_info(database_name, shotno, runno, use_public)
            %% Generate db_info to locate an IMAS database file.
            %     db_info = gen_db_info(database_name, shotno, runno, use_public)
            
            %% check arguments
            if nargin < 4
                use_public = false;
            end
            if nargin < 3
                use_public = false;
                runno = 1;
            end
            
            assert(ischar(database_name),'"database_name" should be a string!');
            assert(isfloat(shotno), '"shotno" should be a integer!');
            assert(isfloat(runno), '"runno" should be a integer!');
            %% set outputs
            db_info = struct();
            db_info.name = database_name;
            db_info.shot = shotno;
            db_info.run  = runno;
            db_info.use_public = use_public;
        end
        
        function flag = is_dbinfo(db_info)
            %% Check if the input is a valid db_info.
            %     flag = is_dbinfo(db_info)
            
            %% set default output
            flag = false;
            %% check
            if ~isstruct(db_info)
                return
            end
            
            info_names = {'name'; 'run'; 'shot'; 'use_public'};
            flag = isequal(info_names, sort(fieldnames(db_info)));
        end
        
        function ids_copy(ids_name, src_db_info, tar_db_info)
            %% Copy a full ids from a IMAS database file into another.
            %     ids_copy(ids_name, src_db_info, tar_db_info)
            
            %% check arguments
            assert(IMASUtils.is_dbinfo(src_db_info), '"src_db_info" is not a valid db_info, use "gen_db_info" to generate a db_info!')
            assert(IMASUtils.is_dbinfo(tar_db_info), '"tar_db_info" is not a valid db_info, use "gen_db_info" to generate a db_info!')
            %% read source imasdb
            src = IMASDB(src_db_info.shot, ids_name);
            src.imasdb_open(src_db_info.name,...
                'RunNo', src_db_info.run, ...
                'UsePublic', src_db_info.use_public ...
                );
            src.imasdb_read();
            src.imasdb_close();
            %% write target imasdb
            tar = IMASDB(tar_db_info.shot, ids_name);
            tar.ids = src.ids;
            tar.imasdb_open(tar_db_info.name,...
                'RunNo', tar_db_info.run, ...
                'UsePublic', tar_db_info.use_public ...
                );
            tar.imasdb_write();
            tar.imasdb_close();
        end
        
        function ids_copy_from_public(ids_name, database_name, shotno, runno)
            %% Copy a full ids from the public IMAS database file to local.
            %     ids_copy_from_public(ids_name, database_name, shotno, runno)
            
            %% check arguments
            if nargin < 4
                runno = 1;
            end
            %% gen db_info
            src_db_info = IMASUtils.gen_db_info(database_name, shotno, runno, true);
            tar_db_info = IMASUtils.gen_db_info(database_name, shotno, runno, false);
            %% copy
            IMASUtils.ids_copy(ids_name, src_db_info, tar_db_info);
        end
        
        function files = imasdb_file_list(database_name, varargin)
            %% List IMAS database files for a certain database_name.
            %     [files, db_paths] = imasdb_list(database_name, 'ShowFullPath', false, 'UsePublic', true)
            
            %% check arguments
            addpath_matutil();
            Args.UsePublic = true;
            Args = parseArgs(varargin, Args, {'UsePublic'});
            %% get db_path
            if Args.UsePublic
                db_home = IMASDB.imasdb_get_path_public();
            else
                db_home = IMASDB.imasdb_get_path_user();
            end
            
            imas_version = IMASDB.env_imas_version();
            db_path = fullfile(...
                db_home, ...
                database_name, ...
                imas_version);
            %% get files
            sub_dirs = rdir(db_path);
            files = [];
            for i=1:length(sub_dirs)
                sub_dir_name = sub_dirs(i).name;
                if ~ sub_dirs(i).isdir || strcmpi(sub_dir_name, '.') || strcmpi(sub_dir_name, '..')
                    continue
                end
                
                tmp_files = dir(fullfile(fullfile(sub_dirs(i).name), '*.datafile'));
                if isempty(files)
                    files = tmp_files;
                else
                    files(end+1:end+length(tmp_files)) = tmp_files;
                end
            end
        end
        
        function [shotlist, runlist] = imasdb_file_parse(files, varargin)
            addpath_matutil();
            Args.Print = true;
            Args = parseArgs(varargin, Args, {'Print'});
            
            shotlist = nan(1,length(files));
            runlist = shotlist;
            if Args.Print
                disp('ShotNumber     RunNumber')
            end
            for i=1:length(files)
                [~, f_name] = fileparts(files(i).name);
                f_name_splits = strsplit(f_name, '_');
                f_name = f_name_splits{end};
                runno = str2double( f_name(end-3:end) );
                shotno = str2double( f_name(1:end-4) );
                
                shotlist(i) = shotno;
                runlist(i) = runno;
                
                if Args.Print
                    disp([sprintf('%-10i', shotno) '  ' sprintf('%4i', runno)])
                end
            end
        end
    end
end