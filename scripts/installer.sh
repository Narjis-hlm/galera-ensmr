#!/usr/bin/env bash
# Mots de passe, certificats, redémarrage propre, droits et MinIO
source "$(dirname "$0")/commun.sh"

ajouter() { grep -q "^$1=" .env || printf '\n%s=%s\n' "$1" "$2" >> .env; }
ajouter BACKEND_PASSWORD "$(openssl rand -hex 16)"
ajouter LECTEUR_PASSWORD "$(openssl rand -hex 16)"
ajouter BACKUP_PASSWORD  "$(openssl rand -hex 16)"
ajouter MINIO_ROOT_USER  minioadmin
ajouter MINIO_ROOT_PASSWORD "$(openssl rand -hex 16)"
ajouter COMPOSE_FILE docker-compose.yml:docker-compose.security.yml
set -a; . ./.env; set +a

if [ ! -f certs/ca.pem ]; then
  mkdir -p certs
  openssl req -x509 -newkey rsa:2048 -nodes -days 825 -subj "/CN=ENSMR CA" \
    -keyout certs/ca-key.pem -out certs/ca.pem
  openssl req -newkey rsa:2048 -nodes -subj "/CN=haproxy" \
    -keyout certs/server-key.pem -out certs/server.csr
  openssl x509 -req -in certs/server.csr -CA certs/ca.pem -CAkey certs/ca-key.pem \
    -CAcreateserial -days 825 -out certs/server-cert.pem -extfile <(printf \
    'subjectAltName=DNS:haproxy,DNS:localhost,DNS:galera1,DNS:galera2,DNS:galera3,IP:127.0.0.1')
  chmod 600 certs/ca-key.pem
  chmod 644 certs/ca.pem certs/server-cert.pem certs/server-key.pem  # lisible par mysql (TP)
  chmod 755 certs
fi
chmod 644 config/tls.cnf

docker compose stop haproxy galera3
docker compose stop galera2
docker compose stop galera1
docker compose -f docker-compose.yml -f docker-compose.security.yml -f docker-compose.bootstrap.yml up -d --wait
docker compose up -d --wait

sed -e "s/__BACKEND__/$BACKEND_PASSWORD/" -e "s/__LECTEUR__/$LECTEUR_PASSWORD/" \
    -e "s/__BACKUP__/$BACKUP_PASSWORD/" sql/droits.sql |
  docker compose exec -T galera1 sh -c 'mariadb -uroot -p"$MARIADB_ROOT_PASSWORD"'

sleep 10
sleep 10
mc mb --ignore-existing "$BUCKET"
echo "Installation terminée."
