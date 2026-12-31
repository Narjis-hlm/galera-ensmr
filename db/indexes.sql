-- indexes.sql : index de performance (à créer APRÈS la mesure "avant")
CREATE INDEX IF NOT EXISTS nametype_index ON records (name, type);
CREATE INDEX IF NOT EXISTS idx_domains_expires ON domains (expires_at);