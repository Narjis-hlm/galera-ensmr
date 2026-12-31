-- =====================================================
-- schema.sql : base dnsdb (owners, domains, records)
-- Moteur InnoDB, cle primaire sur chaque table (Galera)
-- Base sur le schema MySQL de PowerDNS (backend gmysql)
-- =====================================================

-- Pour pouvoir relancer le script a volonte (ATTENTION : efface tout).
-- L'ordre compte a cause des cles etrangeres.
DROP TABLE IF EXISTS records, domains, owners;

-- Table 1 : les proprietaires (table ajoutee par nous)
CREATE TABLE owners (
  id     INT AUTO_INCREMENT,
  nom    VARCHAR(100) NOT NULL,
  email  VARCHAR(150) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_owners_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table 2 : les domaines (colonnes PowerDNS + owner_id + expires_at)
CREATE TABLE domains (
  id               INT AUTO_INCREMENT,
  name             VARCHAR(255) NOT NULL,
  master           VARCHAR(128) DEFAULT NULL,
  last_check       INT DEFAULT NULL,
  type             VARCHAR(8) NOT NULL DEFAULT 'NATIVE',
  notified_serial  INT UNSIGNED DEFAULT NULL,
  account          VARCHAR(40) CHARACTER SET 'utf8' DEFAULT NULL,
  owner_id         INT DEFAULT NULL,
  expires_at       DATE DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY name_index (name),
  CONSTRAINT fk_domains_owner FOREIGN KEY (owner_id)
    REFERENCES owners (id) ON DELETE SET NULL
) ENGINE=InnoDB CHARACTER SET 'latin1';

-- Table 3 : les enregistrements DNS (colonnes PowerDNS)
CREATE TABLE records (
  id         BIGINT AUTO_INCREMENT,
  domain_id  INT DEFAULT NULL,
  name       VARCHAR(255) DEFAULT NULL,
  type       VARCHAR(10) DEFAULT NULL,
  content    VARCHAR(64000) DEFAULT NULL,
  ttl        INT DEFAULT NULL,
  prio       INT DEFAULT NULL,
  disabled   TINYINT(1) DEFAULT 0,
  ordername  VARCHAR(255) BINARY DEFAULT NULL,
  auth       TINYINT(1) DEFAULT 1,
  PRIMARY KEY (id),
  CONSTRAINT fk_records_domain FOREIGN KEY (domain_id)
    REFERENCES domains (id) ON DELETE CASCADE
) ENGINE=InnoDB CHARACTER SET 'latin1';