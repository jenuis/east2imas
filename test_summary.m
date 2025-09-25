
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
    ms = MigrationSummary(shotno);
    ms.mdsread();
    if isempty( ms.pp )
        continue
    end
    data_avail(i) = true;

    ms.ids_fill();
    ms.imasdb_open(DATABASE, 'UsePublic', write2public, 'RunNo', run_no);
    ms.imasdb_write('Occurrence', occurrence);
    ms.imasdb_close();
end
%% disp migrating results
disp('--shotno---')
for i=1:length(shotlist)
    s = ['  ' num2str(shotlist(i))];
    s = [s '   ' num2str(data_avail(i))];
    disp(s)
end
disp('-----------------------')
