
%% clear
clc
%% control
gatherinputs;
data_avail = false(size(shotlist));
%% migrate data
for i = 1:length(shotlist)
    shotno = shotlist(i);
    run_no = runlist(i);
    disp(num2str(shotno, 'Migrating #%i ...'))
    mpointprof = MigrationPointProfile(shotno);
    mpointprof.mdsread();
    if isempty( mpointprof.point_profile_ne.data )
        continue
    end
    data_avail(i) = true;
    mpointprof.ids_fill();
    mpointprof.imasdb_open(DATABASE, 'UsePublic', write2public, 'RunNo', run_no);
    mpointprof.imasdb_write('Occurrence', occurrence);
    mpointprof.imasdb_close();
end
%% disp migrating results
disp('--shotno-data---')
for i=1:length(shotlist)
    s = ['  ' num2str(shotlist(i))];
    s = [s '   ' num2str(data_avail(i))];
    disp(s)
end
disp('------------------------')