"""Remplit owners, domains et records avec des données de test."""
import os
import random
import time

import mariadb
from faker import Faker

# Graine fixe : tout le monde génère les mêmes données
# (seules les dates d'expiration suivent le jour du lancement)
Faker.seed(42)
random.seed(42)
fake = Faker("fr_FR")

NB_DOMAINS = int(os.getenv("N_DOMAINS", "1000"))
NB_OWNERS = max(100, NB_DOMAINS // 10)
NB_RECORDS = NB_DOMAINS * 4
LOT = 1000

conn = mariadb.connect(
    host=os.getenv("DB_HOST", "127.0.0.1"),
    port=int(os.getenv("DB_PORT", "3307")),
    user=os.getenv("DB_USER", "root"),
    password=os.getenv("DB_PASSWORD", "root123"),  # base de test locale
    database=os.getenv("DB_NAME", "dnsdb"),
)
cur = conn.cursor()


def vider(table):
    """Supprime par paquets, pour éviter de grosses transactions sur Galera."""
    while True:
        cur.execute(f"DELETE FROM {table} LIMIT 10000")
        supprimees = cur.rowcount
        conn.commit()
        if supprimees == 0:
            break


def inserer(sql, lignes):
    """Insère par lots, avec un commit par lot."""
    for i in range(0, len(lignes), LOT):
        cur.executemany(sql, lignes[i:i + LOT])
        conn.commit()


# 1. Vider les tables (les enfants d'abord)
for table in ("records", "domains", "owners"):
    vider(table)

# 2. Générer et insérer
debut = time.perf_counter()

inserer(
    "INSERT INTO owners (nom, email) VALUES (?, ?)",
    [(fake.name(), f"user{i}@example.com") for i in range(NB_OWNERS)],
)
cur.execute("SELECT id FROM owners ORDER BY id")
owners = [ligne[0] for ligne in cur.fetchall()]

inserer(
    "INSERT INTO domains (name, owner_id, expires_at) VALUES (?, ?, ?)",
    [
        (f"site{i}.ensmr", random.choice(owners), fake.date_between("-1y", "+3y"))
        for i in range(NB_DOMAINS)
    ],
)
cur.execute("SELECT id, name FROM domains ORDER BY id")
domains = cur.fetchall()

# 4 enregistrements par domaine : A, MX, NS, TXT
records = []
for domain_id, domaine in domains:
    records += [
        (domain_id, f"www.{domaine}", "A", fake.ipv4_private(), 3600),
        (domain_id, domaine, "MX", f"mail.{domaine}", 3600),
        (domain_id, domaine, "NS", f"ns1.{domaine}", 3600),
        (domain_id, domaine, "TXT", fake.sentence(nb_words=4), 3600),
    ]

inserer(
    "INSERT INTO records (domain_id, name, type, content, ttl) "
    "VALUES (?, ?, ?, ?, ?)",
    records,
)

duree = time.perf_counter() - debut

# 3. Vérifier
for table in ("owners", "domains", "records"):
    cur.execute(f"SELECT COUNT(*) FROM {table}")
    print(table, cur.fetchone()[0])
print(f"Durée (génération + insertion) : {duree:.1f} s")

conn.close()