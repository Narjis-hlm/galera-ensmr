#!/usr/bin/env bash
# Usage : sauvegarde.sh froid | chaud | incrementale
source "$(dirname "$0")/commun.sh"
TS=$(date +%Y%m%d_%H%M%S)

backup() {
  docker compose exec -T galera2 mariadb-backup --backup --galera-info \
    --user=backup --password="$BACKUP_PASSWORD" "$@"
}

case "${1:-}" in
  froid)
    NOM=froid_$TS
    trap 'docker compose start galera3' EXIT
    docker compose stop galera3
    docker compose run --rm -T --no-deps --entrypoint tar galera3 -C /var/lib/mysql -czf - . |
      mc pipe "$BUCKET/$NOM.tar.gz"
    ;;
  chaud)
    NOM=complete_$TS
    backup --target-dir=/backups/$NOM
    docker compose exec -T galera2 sh -c "echo $NOM > /backups/dernier"
    docker compose exec -T galera2 tar -C /backups -czf - $NOM | mc pipe "$BUCKET/$NOM.tar.gz"
    ;;
  incrementale)
    NOM=incr_$TS
    BASE=$(docker compose exec -T galera2 cat /backups/dernier)
    backup --target-dir=/backups/$NOM --incremental-basedir=/backups/$BASE
    docker compose exec -T galera2 sh -c "echo $NOM > /backups/dernier"
    docker compose exec -T galera2 tar -C /backups -czf - $NOM | mc pipe "$BUCKET/$NOM.tar.gz"
    ;;
  *) echo "Usage : $0 froid|chaud|incrementale"; exit 1 ;;
esac
echo "Sauvegarde envoyée : $NOM"
