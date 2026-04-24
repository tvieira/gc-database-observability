CREATE USER IF NOT EXISTS 'alice'@'%'   IDENTIFIED BY 'password123';
CREATE USER IF NOT EXISTS 'bob'@'%'     IDENTIFIED BY 'password123';
CREATE USER IF NOT EXISTS 'charlie'@'%' IDENTIFIED BY 'password123';
CREATE USER IF NOT EXISTS 'diana'@'%'   IDENTIFIED BY 'password123';
CREATE USER IF NOT EXISTS 'eve'@'%'     IDENTIFIED BY 'password123';

GRANT SELECT, INSERT, UPDATE, DELETE ON shop.* TO 'alice'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON shop.* TO 'bob'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON shop.* TO 'charlie'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON shop.* TO 'diana'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON shop.* TO 'eve'@'%';

CREATE USER IF NOT EXISTS 'alloy'@'%' IDENTIFIED BY 'alloy_pass';
GRANT PROCESS, REPLICATION CLIENT ON *.* TO 'alloy'@'%';
GRANT SELECT ON performance_schema.* TO 'alloy'@'%';
GRANT SELECT, SHOW VIEW ON *.* TO 'alloy'@'%';
GRANT UPDATE ON performance_schema.* TO 'alloy'@'%';
GRANT UPDATE ON performance_schema.setup_consumers TO 'alloy'@'%';
UPDATE performance_schema.setup_consumers SET ENABLED = 'YES' WHERE NAME = 'events_statements_cpu';
UPDATE performance_schema.setup_consumers SET ENABLED = 'YES' WHERE NAME IN ('events_waits_current', 'events_waits_history');

FLUSH PRIVILEGES;

INSERT INTO performance_schema.setup_actors (HOST, USER, ROLE, ENABLED, HISTORY) VALUES ('%', 'alloy', '%', 'NO', 'NO');
