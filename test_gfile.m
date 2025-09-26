gatherinputs
for i=1:length(shotlist)
    shotno = shotlist(i);
    mg = MigrationGfile(shotno);
    mg.migrate();
end