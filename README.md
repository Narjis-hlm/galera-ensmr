# Cluster MariaDB Galera (.ensmr)

## Première mise en route
1. Copier `.env.example` vers `.env` et changer le mot de passe (sans espaces).
2. `docker compose build galera1`, puis `docker compose -f docker-compose.yml -f docker-compose.bootstrap.yml up -d`
3. `docker compose up -d` (retire l'option de bootstrap de galera1)
4. Créer l'utilisateur de test HAProxy :
   `docker compose exec galera1 mariadb -uroot -p -e "CREATE USER 'haproxy'@'%';"`

## Arrêt propre (galera1 en dernier)
    docker compose stop haproxy galera3
    docker compose stop galera2
    docker compose stop galera1
Pour relancer : étapes 2 et 3.

## Vérification
    docker compose ps
    docker compose exec galera1 mariadb -uroot -p -e "SHOW STATUS LIKE 'wsrep_%';"

## Données et performance (instance seule)

```bash
docker run -d --name maria-seul -e MARIADB_ROOT_PASSWORD=root123 -e MARIADB_DATABASE=dnsdb -p 3307:3306 mariadb:11.4
# attendre environ 30 secondes
docker exec -i maria-seul mariadb -uroot -proot123 dnsdb < db/schema.sql

python -m venv .venv
source .venv/Scripts/activate
pip install --pre "mariadb[binary]" faker

N_DOMAINS=100000 python seed/seed.py
python -m perf.measure avant
docker exec -i maria-seul mariadb -uroot -proot123 dnsdb < db/indexes.sql
python -m perf.measure apres
```
Accès : HAProxy `localhost:3307`, statistiques http://localhost:8404
