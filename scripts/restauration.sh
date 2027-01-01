#!/usr/bin/env bash
# Restaure dans une instance de TEST (le cluster n'est pas modifié).
# restauration.sh froid_X
# restauration.sh complete_X [incr_1 incr_2 ...]   (dans l'ordre)
source "$(dirname "$0")/commun.sh"
[ $# -ge 1 ] || { echo "Usage : $0 NOM [incrementales...]"; mc ls "$BUCKET"; exit 1; }
IMG=galera-ensmr:11.8

docker rm -f galera-restore >/dev/null 2>&1 || true
docker volume rm restore-data restore-work >/dev/null 2>&1 || true
docker volume create restore-data >/dev/null
docker volume create restore-work >/dev/null

extraire() { mc cat "$BUCKET/$1.tar.gz" | docker run --rm -i -v "$2:/dest" --entrypoint tar $IMG -C /dest -xzf -; }
outil() { docker run --rm -v restore-work:/work -v restore-data:/var/lib/mysql --entrypoint "$1" $IMG "${@:2}"; }

if [[ $1 == froid_* ]]; then
  extraire "$1" restore-data
else
  for nom in "$@"; do extraire "$nom" restore-work; done
  outil mariadb-backup --prepare --target-dir=/work/$1
  for inc in "${@:2}"; do
    outil mariadb-backup --prepare --target-dir=/work/$1 --incremental-dir=/work/$inc
  done
  outil mariadb-backup --copy-back --target-dir=/work/$1 --datadir=/var/lib/mysql
fi
outil chown -R mysql:mysql /var/lib/mysql

docker run -d --name galera-restore -v restore-data:/var/lib/mysql $IMG \
  mariadbd --wsrep-on=OFF --wsrep-provider=none >/dev/null
echo "Vérifiez : docker exec -it galera-restore mariadb -uroot -p -e 'SHOW DATABASES;'"
