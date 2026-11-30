#!/usr/bin/env bash
set -euo pipefail

test "$(docker compose port proxy 8080)" = "127.0.0.1:8080"

for service in postgres delivery-api; do
    id=$(docker compose ps -q "$service")
    test "$(docker inspect -f '{{len .HostConfig.PortBindings}}' "$id")" = "0"
done

for service in delivery-api proxy; do
    id=$(docker compose ps -q "$service")
    test "$(docker inspect -f '{{.HostConfig.ReadonlyRootfs}}' "$id")" = "true"
    test "$(docker inspect -f '{{json .HostConfig.CapDrop}}' "$id")" = '["ALL"]'
    docker inspect -f '{{json .HostConfig.SecurityOpt}}' "$id" | grep -q 'no-new-privileges'
    test "$(docker exec "$id" id -u)" != "0"
    test "$(docker inspect -f '{{.HostConfig.Memory}}' "$id")" -gt 0
    test "$(docker inspect -f '{{.HostConfig.NanoCpus}}' "$id")" -gt 0
done

docker compose exec -T delivery-api test -r /run/secrets/postgres_password.txt

echo "PASS: runtime security contract"
