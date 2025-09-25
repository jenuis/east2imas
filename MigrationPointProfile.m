classdef MigrationPointProfile < EAST2IMAS
    properties(Access=private)
        single_time_slice
    end
    
    properties
        %% MDS
        mds_point_tree_name = 'point_analy';
        mds_point_node_name_rho = 'R_point'
        mds_point_node_name_ne  = 'ne_point';
        %% point data
        point_profile_rho = [];
        point_profile_ne  = [];
    end
    
    methods
        function set_diagnostic_description(~)
            error('Not used!')
        end 
        
        function write_diagnostic_description(~)
            error('Not used!')
        end
    end
    
    methods
        function self = MigrationPointProfile(shotno)
            self@EAST2IMAS(shotno);
            self.code_provider = 'ShouXin Wang@ASIPP';
            self.code_name = 'EAST2IMAS-Point';
            self.code_version = 'v0.1.2';
            self.code_comment = 'This code is used to migrate Point data from EAST MDS Server to the IMAS database';
            self.ids_set_name('core_profiles');
        end
        
        function mdsread(self)
            self.point_profile_rho = signal(self.shotno);
            self.point_profile_rho.treename = self.mds_point_tree_name;
            self.point_profile_rho.nodename = self.mds_point_node_name_rho;
            self.single_time_slice = ~self.point_profile_rho.is_signal_time_valid();
            self.point_profile_rho.sigread([], 0);
            
            self.point_profile_ne = signal(self.shotno);
            self.point_profile_ne.treename = self.mds_point_tree_name;
            self.point_profile_ne.nodename = self.mds_point_node_name_ne;
            self.point_profile_ne.sigread([], 0);
        end
        
        function ids_fill(self)
            %% check data
            assert(~isempty(self.point_profile_ne), 'POINT profile data is empty!');
            %% init ids
            self.ids_init();
            %% fill ids data
            time = self.point_profile_ne.time;
            is_homogeneous_time = self.is_homogeneous_time(time);
            self.ids.ids_properties.homogeneous_time = double(is_homogeneous_time);
            self.ids.time = time;
            self.ids.profiles_1d = ids_allocate(self.ids_name, 'profiles_1d', length(time));
            
            for i=1:length(self.ids.profiles_1d)
                if self.single_time_slice
                    self.ids.profiles_1d{i}.electrons.density = self.point_profile_ne.data(:);
                    self.ids.profiles_1d{i}.grid.rho_tor_norm = self.point_profile_rho.data(:);
                else
                    self.ids.profiles_1d{i}.electrons.density = self.point_profile_ne.sigpartdata(time(i));
                    self.ids.profiles_1d{i}.grid.rho_tor_norm = self.point_profile_rho.sigpartdata(time(i));
                end
                
                if ~is_homogeneous_time
                    self.ids.profiles_1d{i}.time = time(i);
                end
            end 
        end
                
    end
end



