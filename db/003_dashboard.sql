-- Faster "latest reading per source" queries for the dashboard.
CREATE INDEX readings_source_ts ON readings (source, ts);

-- Read-only login for Grafana. Set its password afterwards with: \password grafana
CREATE ROLE grafana LOGIN;
GRANT CONNECT ON DATABASE energy TO grafana;
GRANT USAGE ON SCHEMA public TO grafana;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO grafana;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO grafana;
