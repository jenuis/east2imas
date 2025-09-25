clc
clear

id = IMASDB(71320,'equilibrium');
id.imasdb_open('EAST','usepublic','rn',2);
id.imasdb_read();
id.imasdb_close();
id.imasdb_open('EAST');
id.imasdb_write();
id.imasdb_close();
