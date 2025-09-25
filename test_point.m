
%% clear
clc
%% control
gatherinputs;
data_avail = false(size(shotlist));
%% write MD
mpoint = MigrationPoint(0);
mpoint.write_diagnostic_description(DATABASE_MD, 'UsePublic', write2public);
%% migrate data
for i = 1:length(shotlist)
    shotno = shotlist(i);
    run_no = runlist(i);
    disp(num2str(shotno, 'Migrating #%i ...'))
    mpoint = MigrationPoint(shotno);
    mpoint.mdsread();
    if isempty( mpoint.point_sig.data )
        continue
    end
    data_avail(i) = true;
    mpoint.ids_fill();
    mpoint.imasdb_open(DATABASE, 'UsePublic', write2public, 'RunNo', run_no);
    mpoint.imasdb_write('Occurrence', occurrence);
    mpoint.imasdb_close();
end
%% disp migrating results
disp('--shotno-data---')
for i=1:length(shotlist)
    s = ['  ' num2str(shotlist(i))];
    s = [s '   ' num2str(data_avail(i))];
    disp(s)
end
disp('-----------------------')