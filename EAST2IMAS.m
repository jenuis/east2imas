classdef (Abstract) EAST2IMAS < IMASDB   
    methods(Abstract)
        set_diagnostic_description(self)
        
        write_diagnostic_description(self)
        
        ids_fill(self)
    end
    
    methods(Access=protected)
        function check_properties(self)
            assert(strcmpi(self.code_comment, "This is the abstract class for data migration!"), "code properties should be overrode in the child class!")
            assert(strcmpi(self.ids_name, ''), "ids_name should be set in the child class!")
        end
    end
    
    methods
        function self = EAST2IMAS(shotno)
            %% Initialization function of EAST2IMAS
            %     self = EAST2IMAS(shotno)
            
            %% call parent init method
            self@IMASDB(shotno)
            %% set properties
            self.shotno = shotno;
            
            self.code_provider = 'Xiang LIU@ASIPP';
            self.code_name = 'east2imas';
            self.code_version = 'v0.1.2';
            self.code_comment = 'This is the abstract class for data migration!';
            %% check if properties have been overridden
            self.check_properties()
            %% load repos
            addpath_mdslab('shotinfo');
        end               
    end
end



