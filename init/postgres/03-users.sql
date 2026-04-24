\c shop;

CREATE USER alice   WITH PASSWORD 'password123';
CREATE USER bob     WITH PASSWORD 'password123';
CREATE USER charlie WITH PASSWORD 'password123';
CREATE USER diana   WITH PASSWORD 'password123';
CREATE USER eve     WITH PASSWORD 'password123';

GRANT CONNECT ON DATABASE shop TO alice, bob, charlie, diana, eve;
GRANT USAGE ON SCHEMA public TO alice, bob, charlie, diana, eve;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO alice, bob, charlie, diana, eve;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO alice, bob, charlie, diana, eve;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO alice, bob, charlie, diana, eve;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO alice, bob, charlie, diana, eve;

CREATE USER alloy WITH PASSWORD 'alloy_pass';
GRANT pg_monitor TO alloy;
GRANT pg_read_all_stats TO alloy;
GRANT CONNECT ON DATABASE shop TO alloy;
GRANT USAGE ON SCHEMA public TO alloy;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO alloy;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT ON TABLES TO alloy;
ALTER ROLE alloy SET pg_stat_statements.track = 'none';
