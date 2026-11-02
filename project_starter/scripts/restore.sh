#!/usr/bin/env bash
set -Eeuo pipefail

BACKUP_FILE="${BACKUP_FILE:-backups/TD03/delivery.dump}"
RESTORE_CONTAINER="${RESTORE_CONTAINER:-td03-restore-check}"
RESTORE_VOLUME="${RESTORE_VOLUME:-td03-restore-check-data}"
DB_NAME="${DB_NAME:-delivery}"
DB_USER="${DB_USER:-delivery}"

cd "$(dirname "$0")/.."

echo "=== VERIFY BACKUP ==="

test -s "$BACKUP_FILE"
test -f "$BACKUP_FILE.sha256"
sha256sum -c "$BACKUP_FILE.sha256"

echo "=== CHECK RESTORE TARGET ==="

if docker container inspect "$RESTORE_CONTAINER" >/dev/null 2>&1; then
  echo "ERROR: Restore container already exists." >&2
  exit 1
fi

if docker volume inspect "$RESTORE_VOLUME" >/dev/null 2>&1; then
  echo "ERROR: Restore volume already exists." >&2
  exit 1
fi

source scripts/course-env.sh

docker volume create "$RESTORE_VOLUME"

echo "=== START RESTORE DATABASE ==="

docker run -d \
  --name "$RESTORE_CONTAINER" \
  --network td03-data-net \
  --mount "type=volume,src=$RESTORE_VOLUME,dst=/var/lib/postgresql/data" \
  --mount type=volume,src=td03-postgres-secret,dst=/run/secrets,readonly \
  -e POSTGRES_DB="$DB_NAME" \
  -e POSTGRES_USER="$DB_USER" \
  -e POSTGRES_PASSWORD_FILE=/run/secrets/postgres_password.txt \
  "$POSTGRES_IMAGE" >/dev/null

echo "=== WAIT FOR POSTGRESQL ==="

READY=0

for i in $(seq 1 30); do
  if docker exec "$RESTORE_CONTAINER" \
    pg_isready -U "$DB_USER" -d "$DB_NAME" >/dev/null 2>&1; then
    READY=1
    break
  fi
  sleep 2
done

if [ "$READY" -ne 1 ]; then
  echo "ERROR: PostgreSQL did not become ready." >&2
  exit 1
fi

echo "=== RESTORE DATABASE ==="

timeout 60s docker exec -i "$RESTORE_CONTAINER" \
  pg_restore \
  -U "$DB_USER" \
  -d "$DB_NAME" \
  --no-owner \
  --no-privileges \
  --exit-on-error \
  < "$BACKUP_FILE"

echo "=== VERIFY RESTORED DATA ==="

docker exec "$RESTORE_CONTAINER" \
  psql -U "$DB_USER" -d "$DB_NAME" \
  -c "SELECT * FROM items;"

echo "SUCCESS: Backup restored in $RESTORE_CONTAINER"
