classdef MigrationGfile < handle
    properties(Access=private)
        run_file = 'runfreegs.py'
    end
    properties
        gfile_dir = '.';
        shotno;
        ip;
        para;
        betap;
        pf = {};
        show = false;
    end
    methods(Access=private)
        function check_para(self)
            assert(isa(self.para, 'shotpara'), 'Call mdsread first!')            
        end
        
        function time_slice = correct_time_slice(self, time_slice)
            self.check_para();
            time_ind = timerngind(self.para.mftime, time_slice);
            time_slice = self.para.mftime(time_ind(1));
        end
        
        function contents = gen_para(self, time_slice)
            self.check_para();
            
            assert(~isempty(inrange(self.para.mftime([1 end]), time_slice)), 'time slice not in range!')
            time_slice = self.correct_time_slice(time_slice);
            
            Ip = signal_slice(self.ip, time_slice);
            Betap = signal_slice(self.betap, time_slice);
            Maxis = signal_slice(self.para.maxisloc, time_slice);
            
            time_ind = timerngind(self.para.mfbdryrz.time, time_slice);
            rbdry = self.para.mfbdryrz.data(1,:,time_ind(1));
            zbdry = self.para.mfbdryrz.data(2,:,time_ind(1));
            
            pf_currents = {};
            for i=1:length(self.pf)
                tmp = signal_slice(self.pf{i}, time_slice);
                pf_currents{i} = num2str( tmp.data*100 );
            end
            
            if self.show
                contents = {'show = True'};
            else
                contents = {'show = False'};
            end
            contents{end+1} = ['gfile_dir = ' '"' self.gfile_dir '"'];
            contents{end+1} = ['shot = ' num2str(self.shotno)];
            contents{end+1} = ['time = ' num2str(time_slice*1e3)];
            contents{end+1} = ['betap = ' num2str(Betap.data)];
            contents{end+1} = ['Ip = ' num2str(Ip.data*1e3)];
            contents{end+1} = ['Rc = ' num2str(Maxis.data(1))];
            contents{end+1} = ['Zc = ' num2str(Maxis.data(2))];
            contents{end+1} = ['Bt = ' num2str(self.para.bt)];
            contents{end+1} = ['pf_currents = [' strjoin(pf_currents,',') ']'];

            contents{end+1} = 'lcfs_locs = []';
            
            for i=1:length(rbdry)
                if rbdry(i) < 1
                    continue
                end
                contents{end+1} = ['lcfs_locs.append((' num2str(rbdry(i)) ',' num2str(zbdry(i)) '))'];
            end
        end
                
        function fn = get_run_filename(self, time_slice, only_filename, with_uuid)
            if nargin < 4
                with_uuid = false;
            end
            if nargin < 3
                only_filename = false;
            end
            if nargin < 2
                time_slice = nan;
            else
                time_slice = self.correct_time_slice(time_slice);
            end
            fn = ['freegs_' num2str(self.shotno) '_' num2str(time_slice)];
            if with_uuid
                fn = [fn '_uuid_' char(matlab.lang.internal.uuid())];
            end
            if only_filename
                return
            end
            fn = [fn '.py'];
        end
    end
    methods
        function self = MigrationGfile(shotno, gfile_dir)
            %% check arguments
            self.shotno = shotno;
            if nargin >= 2
                self.gfile_dir = gfile_dir;
            end
            addpath_mdslab('shotinfo');
            %% check ip
            self.ip = proc_ip(self.shotno);
            assert(self.ip.status == 1, 'Invalid shot')
        end
        
        function mdsread(self, time_range)
            %% check arguments
            if nargin < 2
                time_range = [];
            end
            %% read para
            self.para = shotpara(self.shotno);
            self.para.readmftime();
            self.betap = proc_betap(self.shotno, time_range, self.para.EfitTree);
            self.para.readit();
            self.para.readmaxis(time_range);
            self.para.readmfbdryrz(time_range);
            %% read PF
            for i=1:14
                self.pf{i} = signal(self.shotno, 'pcs_east', ['pf' num2str(i)], 'tr', time_range, 'rn');
            end
            %% cal
            self.para.calbt();            
        end
        
        function gen_script(self, time_slice)
            assert(isa(self.para, 'shotpara'), 'Call mdsread first!')
            contents = self.gen_para(time_slice);
            contents{end+1} = '';
            contents{end+1} = 'import freegs';
            contents{end+1} = 'from freegs import geqdsk';
            contents{end+1} = 'import os';
            contents{end+1} = '';
            txt = [strjoin(contents, '\n') fileread(self.run_file)];
            fh = fopen(self.get_run_filename(time_slice), 'w');
            fprintf(fh, '%s', txt);
            fclose(fh);
        end
        
        function migrate(self, time_slice)
            %% single time slice
            if nargin == 2
                script_name = self.get_run_filename(time_slice);
                if ~exist(script_name, 'file')
                    self.gen_script(time_slice)
                end
                disp(['Migrate Gfile: ' num2str(self.shotno) '@' num2str(time_slice) 's...'])
                system(['python ' script_name])
                delete(script_name)
                disp('Done')
                return
            end
            %% recursive call
            if ~isa(self.para, 'shotpara')
                self.mdsread
            end
            [~, times]=timerngind(self.para.mftime, self.betap.time([1 end]));
            parfor i=1:length(times)
                time_slice = times(i);
                self.migrate(time_slice)
            end
        end
    end
end