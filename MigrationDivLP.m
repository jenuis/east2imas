classdef MigrationDivLP < EAST2IMAS
    properties
        %% diagnostic description
        md_shotno = 97039;
        md_distrib_info = struct();
        %% MDS
        mds_divlp_name_pattern = '%s%02i';
        mds_divlp_tree_name = 'east_1';
        %% point data
        prb_data = [];
    end
    
    methods
        function self = MigrationDivLP(shotno)
            self@EAST2IMAS(shotno);
            self.code_provider = 'Xiang Liu@ASIPP';
            self.code_name = 'EAST2IMAS-DivLP';
            self.code_version = 'v0.1.1';
            self.code_comment = 'This code is used to migrate DivLP data from EAST MDS Server to the IMAS database';
            self.ids_set_name('langmuir_probes');
            addpath_mdslab('divlp')
        end
        
        function set_diagnostic_description(self, shotno)
            if nargin < 2
                shotno = self.shotno;
            end
            
            pos_tags = {'ui', 'uo', 'li', 'lo'};
            for i=1:length(pos_tags)
                pos_tag = pos_tags{i};
                pb = prbbase(shotno, pos_tag);
                port_names = pb.prb_list_portnames();
                for j=1:length(port_names)
                    port_name = port_names{j};
                    tag = pos_tag;
                    if ~isempty(port_name)
                        tag = [tag port_name];
                    end
%                     disp(tag)
                    pb.prb_set_portname(port_name);
                    channels = pb.prb_extract_distinfo('channel');
                    R = pb.prb_extract_distinfo('r');
                    Z = pb.prb_extract_distinfo('z');
                    for k=1:length(channels)
                        id = num2str(channels(k), [pos_tag '%02i']);
%                         disp(id)
                        self.md_distrib_info.(id).r = R(k);
                        self.md_distrib_info.(id).z = Z(k);
                        name = id;
                        if ~isempty(port_name)
                            name = [id '-' port_name];
                        end
                        self.md_distrib_info.(id).name = name;
                    end
                end
            end
        end
        
        function [pos_tag, port_name, channel_no] = get_prb_info(self, prb_identifier)
            assert(isfield(self.md_distrib_info, prb_identifier), 'Can not find this probe identifier');
            id = prb_identifier;
            pos_tag = id(1:2);
            channel_no = str2double(id(3:end));
            name = self.md_distrib_info.(id).name;
            
            if strcmpi(id, name)
                port_name = '';
            else
                str_splits = strsplit(name,'-');
                port_name = str_splits{end};
            end
        end
        
        function mdsread(self)
            phy_types = {'is', 'js'};
            self.set_diagnostic_description(self.shotno);
            prb_identifiers = fieldnames(self.md_distrib_info);
            prb_nos = length(prb_identifiers);
            self.prb_data = struct();
            for i=1:prb_nos
                for j=1:length(phy_types)
                    id = prb_identifiers{i};
                    [pos_tag, port_name] = get_prb_info(self, id);
                    
                    phy_type = phy_types{j};
                    tag = [pos_tag port_name];
                    if isfield(self.prb_data, tag)
                        pd = self.prb_data.(tag);
                    else
                        pd = prbdata(self.shotno, pos_tag, port_name);
                    end
                    if isempty(pd.(phy_type))
                        pd.load(phy_type)
                    else
                        continue
                    end
                    self.prb_data.(tag) = pd;
                end
            end
        end
                        
        function write_diagnostic_description(self, database_name, varargin)
            %% init ids
            prb_identifiers = fieldnames(self.md_distrib_info);
            prb_nos = length(prb_identifiers);
            assert(prb_nos, 'MD info is empty!')
            self.ids_init();
            %% fill ids data
            self.ids.ids_properties.homogeneous_time = 1; % dummy
            self.ids.time = -9e40; % dummy
            self.ids.embedded = ids_allocate(self.ids_name, 'embedded', prb_nos);
            for i=1:prb_nos
                id = prb_identifiers{i};
                self.ids.embedded{i}.identifier = id;
                self.ids.embedded{i}.name = self.md_distrib_info.(id).name;
                self.ids.embedded{i}.position.r = self.md_distrib_info.(id).r;
                self.ids.embedded{i}.position.z = self.md_distrib_info.(id).z;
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
            assert(~isempty(self.prb_data), 'DivLP data is empty!');
            %% init ids
            self.ids_init();
            phy_map.is = 'ion_saturation_current';
            phy_map.js = 'j_i_saturation'; % TODO: consider units
            %% prepare
            pd_list = fieldnames(self.prb_data);
            pd_1st = self.prb_data.(pd_list{1});
            pd_field_names = fieldnames(pd_1st);
            phy_types = {};
            for i=1:length(pd_field_names)
                phy_type_tmp = pd_field_names{i};
                if isa(pd_1st.(phy_type_tmp), 'prbdataraw') || ...
                        isa(pd_1st.(phy_type_tmp), 'prbdatacal')
                    assert(any(contains(fieldnames(phy_map), phy_type_tmp)), "Not support phy_type!")
                    phy_types{end+1} = phy_type_tmp;
                end
            end
            assert(length(phy_types), "No prb data has been loaded!")
            prb_identifiers = fieldnames(self.md_distrib_info);
            prb_nos = length(prb_identifiers);
            %% fill ids data
            time = pd_1st.(phy_types{1}).time;
            is_homogeneous_time = self.is_homogeneous_time(time);
            self.ids.ids_properties.homogeneous_time = double(is_homogeneous_time);
            self.ids.time = time;
            self.ids.embedded = ids_allocate(self.ids_name, 'embedded', prb_nos);
            self.ids.reciprocating = []; % TODO: check why this should be removed
            for i=1:prb_nos
                id = prb_identifiers{i};
                [pos_tag, port_name, channel_no] = get_prb_info(self, id);
                tag = [pos_tag port_name];
                pd = self.prb_data.(tag);
                for j=1:length(phy_types)
                    phy_type = phy_types{j};
                    prb_mds_nodename = sprintf(self.mds_divlp_name_pattern, [pos_tag phy_type], channel_no);
                    pds = pd.(phy_type);
                    vals = pds.sigunbund(prb_mds_nodename);
                    self.ids.embedded{i}.(phy_map.(phy_type)).data = vals;
                end
                if ~is_homogeneous_time
                    self.ids.embedded{i}.time = time;
                end
            end
        end
                
    end
end



