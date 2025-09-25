
%% clear
clc
%% control
gatherinputs;
raw_avail = false(size(shotlist));
profile_avail = raw_avail;
%% write MD
mece = MigrationECE(0);
% mece.write_diagnostic_description(DATABASE_MD, 'UsePublic', write2public);
assert(exist('shotlist', 'var'), 'shotlist not set!')
assert(exist('runlist', 'var'), 'runlist not set!')
if isempty(gcp('nocreate'))
    parpool(4)
end
%% migrate data
parfor i = 1:length(shotlist)
    shotno = shotlist(i);
    disp(num2str(shotno, 'Migrating #%i ...'))
    mece = MigrationECE(shotno);
    try
        mece.mdsread_raw();
    catch ME
        warning(ME.message)
        continue
    end
    if isempty( mece.hrs_raw.data )
        continue
    end
    raw_avail(i) = true;
%     try
%         mece.mdsread_profile();
%         profile_avail(i) = true;
%     catch
%     end
    mece.ids_fill();
%     if exist('runlist', 'var')
        run_no = runlist(i);
%     end
    mece.imasdb_open(DATABASE, 'UsePublic', write2public, 'RunNo', run_no);
    mece.imasdb_write('Occurrence', occurrence);
    mece.imasdb_close();
end
%% disp migrating results
disp('--shotno-raw-profile---')
for i=1:length(shotlist)
    s = ['  ' num2str(shotlist(i))];
    s = [s '   ' num2str(raw_avail(i))];
    s = [s '   ' num2str(profile_avail(i))];
    disp(s)
end
disp('-----------------------')
delete(gcp('nocreate'))