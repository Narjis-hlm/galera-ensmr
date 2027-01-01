set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
[ -f .env ] && { set -a; . ./.env; set +a; }
BUCKET=local/galera-backups
mc() { docker compose run --rm -T --no-deps mc "$@"; }
