-- indexes.sql : index de performance (a creer APRES la mesure "avant")
CREATE INDEX nametype_index ON records (name, type);
CREATE INDEX idx_domains_expires ON domains (expires_at);