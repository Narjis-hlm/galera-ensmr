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

Accès : HAProxy `localhost:3307`, statistiques http://localhost:8404
