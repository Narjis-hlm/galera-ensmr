from backend.db import get_connection

# Colonnes autorisées (protège contre l'injection SQL)
TABLES = {
    "owners": {"nom", "email"},
    "domains": {"name", "type", "owner_id", "expires_at"},
    "records": {"domain_id", "name", "type", "content", "ttl"},
}


def _verifier(table, champs=()):
    if table not in TABLES or not set(champs) <= TABLES[table]:
        raise ValueError("Table ou colonne non autorisée")


def _executer(sql, params=(), lecture=False):
    conn = get_connection()
    try:
        cur = conn.cursor(dictionary=True)
        cur.execute(sql, params)
        if lecture:
            return cur.fetchall()
        conn.commit()
        return cur.lastrowid, cur.rowcount
    finally:
        conn.close()


def ajouter(table, **champs):
    _verifier(table, champs)
    colonnes = ", ".join(champs)
    marques = ", ".join("?" * len(champs))
    sql = f"INSERT INTO {table} ({colonnes}) VALUES ({marques})"
    return _executer(sql, tuple(champs.values()))[0]


def lire(table, id):
    _verifier(table)
    return _executer(f"SELECT * FROM {table} WHERE id = ?", (id,), True)


def modifier(table, id, **champs):
    _verifier(table, champs)
    valeurs = ", ".join(f"{c} = ?" for c in champs)
    sql = f"UPDATE {table} SET {valeurs} WHERE id = ?"
    return _executer(sql, (*champs.values(), id))[1]


def supprimer(table, id):
    _verifier(table)
    return _executer(f"DELETE FROM {table} WHERE id = ?", (id,))[1]


def enregistrements_du_proprietaire(owner_id):
    sql = """
        SELECT o.nom, d.name AS domaine, r.name, r.type, r.content
        FROM owners o
        JOIN domains d ON d.owner_id = o.id
        JOIN records r ON r.domain_id = d.id
        WHERE o.id = ?
    """
    return _executer(sql, (owner_id,), True)