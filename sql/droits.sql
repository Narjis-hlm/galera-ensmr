CREATE DATABASE IF NOT EXISTS ensmr_db;

CREATE ROLE IF NOT EXISTS role_backend, role_lecture, role_backup;
GRANT SELECT, INSERT, UPDATE, DELETE ON ensmr_db.* TO role_backend;
GRANT SELECT ON ensmr_db.* TO role_lecture;
GRANT RELOAD, PROCESS, LOCK TABLES, BINLOG MONITOR, REPLICA MONITOR ON *.* TO role_backup;

CREATE USER IF NOT EXISTS 'backend'@'%' IDENTIFIED BY '__BACKEND__' REQUIRE SSL;
CREATE USER IF NOT EXISTS 'lecteur'@'%' IDENTIFIED BY '__LECTEUR__' REQUIRE SSL;
CREATE USER IF NOT EXISTS 'backup'@'localhost' IDENTIFIED BY '__BACKUP__';
CREATE USER IF NOT EXISTS 'haproxy'@'%';

GRANT role_backend TO 'backend'@'%';
GRANT role_lecture TO 'lecteur'@'%';
GRANT role_backup TO 'backup'@'localhost';
SET DEFAULT ROLE role_backend FOR 'backend'@'%';
SET DEFAULT ROLE role_lecture FOR 'lecteur'@'%';
SET DEFAULT ROLE role_backup FOR 'backup'@'localhost';
