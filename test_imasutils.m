clc
clear
close all
%% ctrl
database_name = 'EAST';
shotno = 66740;
%% copy equlibrium and core_profiles to local imas database
eq_info = IMASUtils.gen_db_info(database_name, shotno, 1, true);
core_info = IMASUtils.gen_db_info(database_name, shotno, 2, true);

local_info = IMASUtils.gen_db_info(database_name, shotno, 1);

IMASUtils.ids_copy('equilibrium', eq_info, local_info);
IMASUtils.ids_copy('core_profiles', core_info, local_info);