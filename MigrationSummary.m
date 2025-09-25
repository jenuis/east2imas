classdef MigrationSummary < IMASDB
    properties
        pp = [];
    end
    
    methods
        function self = MigrationSummary(shotno)
            %% call parent init method
            self@IMASDB(shotno)
            %% set properties
            self.shotno = shotno;
            
            self.code_provider = 'Xiang LIU@ASIPP';
            self.code_name = 'MigrationSummary';
            self.code_version = 'v0.0.1';
            self.code_comment = 'The class to migrate general shot information for summary ids!';
            self.ids_set_name('summary');
        end
        
        function mdsread(self)
            self.pp = plasmapara(self.shotno);
        end
        
        function ids_fill(self)
            %% check data
            assert(~isempty(self.pp), 'call "mdsread()" to set property "pp"!');
            time = self.pp.time;
            %% init ids
            self.ids_init();
            %% set homogeneous_time
            is_homogeneous_time = self.is_homogeneous_time(time);
            self.ids.ids_properties.homogeneous_time = double(is_homogeneous_time);
            self.ids.time = time;
            %% fill data
            self.ids.global_quantities.ip.value = self.pp.ip * 1e3;
            self.ids.global_quantities.v_loop.value = self.pp.vloop;
            self.ids.global_quantities.energy_mhd.value = self.pp.wmhd;
            self.ids.global_quantities.b0.value = ones(size(time)) * self.pp.bt;
            self.ids.global_quantities.q_95.value = self.pp.q95;
            
            %TODO: Separate ECH LHW sources
            self.ids.heating_current_drive.ec{1}.power.value = self.pp.ech * 1e6;
            self.ids.heating_current_drive.ic{1}.power.value = self.pp.icrf * 1e6;
            self.ids.heating_current_drive.lh{1}.power.value = self.pp.lhw * 1e6;
            self.ids.heating_current_drive.nbi{1}.power.value = self.pp.nbi * 1e6;
        end
    end
end