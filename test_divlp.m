
%% clear
clc
%% control
gatherinputs;
data_avail = false(size(shotlist));
%% write MD
mdivlp = MigrationDivLP(0);
% mdivlp.set_diagnostic_description(97039);
% mdivlp.write_diagnostic_description(DATABASE_MD, 'UsePublic', write2public);
assert(exist('shotlist', 'var'), 'shotlist not set!')
assert(exist('runlist', 'var'), 'runlist not set!')
if isempty(gcp('nocreate'))
    parpool(4)
end
%% migrate data
parfor i = 1:length(shotlist)
    shotno = shotlist(i);
    run_no = runlist(i);
    disp(num2str(shotno, 'Migrating #%i ...'))
    mdivlp = MigrationDivLP(shotno);
    try
        mdivlp.mdsread();
    catch ME
        warning(ME.message)
        continue
    end
    if isempty( mdivlp.prb_data ) || isempty(fieldnames(mdivlp.prb_data))
        continue
    end
    data_avail(i) = true;
    mdivlp.ids_fill();
    mdivlp.imasdb_open(DATABASE, 'UsePublic', write2public, 'RunNo', run_no);
    mdivlp.imasdb_write('Occurrence', occurrence);
    mdivlp.imasdb_close();
end
%% disp migrating results
disp('--shotno-data---')
for i=1:length(shotlist)
    s = ['  ' num2str(shotlist(i))];
    s = [s '   ' num2str(data_avail(i))];
    disp(s)
end
disp('-----------------------')
delete(gcp('nocreate'))