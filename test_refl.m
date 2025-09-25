%% clear
clc
%% control
gatherinputs;
data_avail = false(size(shotlist));
%% write MD
mrefl = MigrationRefl(0);
mrefl.write_diagnostic_description(DATABASE_MD, 'UsePublic', write2public, 'RunNo', run_no);

%% migrate data
for i = 1:length(shotlist)
    shotno = shotlist(i);
    run_no = runlist(i);
    disp(num2str(shotno, 'Migrating #%i ...'))
    mrefl = MigrationRefl(shotno);
    mrefl.mdsrefl();
    if strcmp(class(mrefl.refl_sig.ne),'char')
        continue
    end
    data_avail(i) = true;
    mrefl.ids_fill();
    mrefl.imasdb_open(DATABASE, 'UsePublic', write2public);
    mrefl.imasdb_write('Occurrence', occurrence);
    mrefl.imasdb_close();

end
%% disp migrating results
disp('--shotno-data---')
for i=1:length(shotlist)
    s = ['  ' num2str(shotlist(i))];
    s = [s '   ' num2str(data_avail(i))];
    disp(s)
end
disp('-----------------------')