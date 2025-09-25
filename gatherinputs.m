
%% constants
DATABASE_MD = 'EAST_MD';
DATABASE = 'EAST';
%% inputs
window_title = 'Gather Inputs';

write2public = strcmpi( questdlg('Write to "public" database?', window_title, 'Yes', 'No', 'No'), 'yes' );

if ~exist('runlist', 'var')
    answer = inputdlg('Run Number:', window_title, 1, {'1'});
    runlist = str2double(answer{1});
    assert(runlist > 0, 'Run Number should be greater than 0!')
end

answer = inputdlg('Occurrence:', window_title, 1, {'0'});
occurrence = str2double(answer{1});

if ~exist('shotlist', 'var')
    answer = inputdlg('Shot Number:', window_title, 1, {['all shots in "' DATABASE '"']});
    if contains(answer, DATABASE)
        imasdb_files = IMASUtils.imasdb_file_list(DATABASE);
        [shotlist, runlist] = IMASUtils.imasdb_file_parse(imasdb_files, 'print', 0);
        disp('"Run Number" is automatically adjusted.')
    else
        shotlist = str2double(answer{1});
        assert(shotlist > 0, 'Shot Number should be greater than 0!')
    end
end

if length(runlist) < length(shotlist)
    runlist = ones(size(shotlist))*runlist;
end