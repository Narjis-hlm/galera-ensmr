import sys, time, statistics
from backend.db import get_connection

REQUETES = {
    "Q1": "SELECT content, ttl FROM records "
          "WHERE name = 'www.site1234.ensmr' AND type = 'A'",
    "Q2": "SELECT o.nom, d.name, r.type, r.content FROM owners o "
          "JOIN domains d ON d.owner_id = o.id "
          "JOIN records r ON r.domain_id = d.id "
          "WHERE o.email = 'user42@example.com'",
    "Q3": "SELECT name, expires_at FROM domains WHERE expires_at "
          "BETWEEN CURDATE() AND CURDATE() + INTERVAL 30 DAY",
}

phase = sys.argv[1]  # "avant" ou "apres"
conn = get_connection()
cur = conn.cursor()

with open(f"perf/results/{phase}.csv", "w") as f:
    f.write("requete,moyenne_ms,mediane_ms\n")
    for nom, sql in REQUETES.items():
        temps = []
        for _ in range(200):
            t0 = time.perf_counter()
            cur.execute(sql)
            cur.fetchall()
            temps.append((time.perf_counter() - t0) * 1000)
        ligne = f"{nom},{statistics.mean(temps):.2f},{statistics.median(temps):.2f}"
        print(ligne)
        f.write(ligne + "\n")

conn.close()