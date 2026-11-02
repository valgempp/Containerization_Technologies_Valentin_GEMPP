# TD3 - Docker Networking, Volumes and Secrets

## 1. Docker Network

I created an internal Docker bridge network named `td03-data-net`.

The API and PostgreSQL containers communicate through this network.
No database or API ports were published on the host.

Evidence: `network.txt` and `containers.txt`.

## 2. Docker Volumes

I created separate Docker volumes:

- `td03-postgres-data`: persistent PostgreSQL data.
- `td03-postgres-secret`: PostgreSQL password file.
- `td03-restore-data`: first restoration test.
- `td03-restore-check-data`: restoration test using the script.

The password is stored in a Docker volume and mounted read-only in the containers.

Evidence: `volumes.txt`.

## 3. API and Database Connection

I started PostgreSQL and the API using `docker run`.

The API was started from the GHCR image created during TD2.

The API health status was `healthy`.

The `/readyz` endpoint returned HTTP 200 with:

`{"dependency":"postgres","status":"ready"}`

This confirms that the API can connect to PostgreSQL.

Evidence: `api-health.txt`.

## 4. Data Persistence

I inserted an item into the PostgreSQL database:

`TD3 persistence test`

I stopped and restarted PostgreSQL.

After the restart, the item was still present in the `items` table.

This confirms that the Docker volume preserves the database data.

Evidence: `original-data.txt`.

## 5. Backup

I created a PostgreSQL backup using `pg_dump` with the custom format.

I implemented `scripts/backup.sh` to create and validate the backup and generate a SHA-256 checksum.

The checksum verification returned `OK`.

Evidence: `backup-checksum.txt`.

## 6. Restore

I restored the backup into a separate PostgreSQL container and volume.

I also implemented `scripts/restore.sh` to verify the checksum and restore the backup into a new disposable target.

The restored database contained the same item, ID and creation timestamp as the original database.

The original database was not overwritten.

Evidence: `restored-data.txt`.

## 7. Result

The Docker network, persistent volumes, secret file, database connection, backup and restoration tests were successful.
