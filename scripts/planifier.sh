#!/usr/bin/env bash
# Installe les tâches cron : incrémentale chaque heure, complète chaque nuit, froide le dimanche
D="$(cd "$(dirname "$0")/.." && pwd)"
{ crontab -l 2>/dev/null | grep -v "# galera-backup"
  echo "0 1 * * * $D/scripts/sauvegarde.sh chaud >> $D/sauvegarde.log 2>&1 # galera-backup"
  echo "0 3-23 * * * $D/scripts/sauvegarde.sh incrementale >> $D/sauvegarde.log 2>&1 # galera-backup"
  echo "0 2 * * 0 $D/scripts/sauvegarde.sh froid >> $D/sauvegarde.log 2>&1 # galera-backup"
} | crontab -
crontab -l
