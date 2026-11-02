#!/usr/bin/env bash
set -Eeuo pipefail

DB_CONTAINER="${DB_CONTAINER:-td03-postgres}"
DB_NAME="${DB_NAME:-delivery}"
DB_USER="${DB_USER:-delivery}"
BACKUP_DIR="${BACKUP_DIR:-backups/TD03}"

mkdir -p "$BACKUP_DIR"

BACKUP_FILE="$BACKUP_DIR/delivery.dump"
TEMP_FILE="$(mktemp "$BACKUP_DIR/.delivery.XXXXXX")"

trap 'rm -f "$TEMP_FILE"' EXIT

echo "Creating PostgreSQL backup..."

timeout 60s docker exec "$DB_CONTAINER" \
  pg_dump -U "$DB_USER" -d "$DB_NAME" -Fc \
  > "$TEMP_FILE"

test -s "$TEMP_FILE"

echo "Validating backup..."

timeout 30s docker exec -i "$DB_CONTAINER" \
  pg_restore --list < "$TEMP_FILE" > /dev/null

mv "$TEMP_FILE" "$BACKUP_FILE"

sha256sum "$BACKUP_FILE" > "$BACKUP_FILE.sha256"

echo "Backup created: $BACKUP_FILE"
echo "Checksum:"
cat "$BACKUP_FILE.sha256"
