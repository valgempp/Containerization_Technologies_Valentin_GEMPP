#!/usr/bin/env bash
set -euo pipefail

bash scripts/smoke.sh

test "$(docker compose port proxy 8080)" = "127.0.0.1:8080"

for service in postgres delivery-api; do
    container=$(docker compose ps -q "$service")
    test -n "$container"
    test "$(docker inspect --format '{{len .HostConfig.PortBindings}}' "$container")" = "0"
done

curl -fsS http://127.0.0.1:8080/api/items | python3 -c '
import json
import sys
data = json.load(sys.stdin)
assert any(item["name"] == "TD3 persistence test" for item in data["items"])
'

source release.env

container=$(docker compose ps -q delivery-api)
expected=$(docker image inspect "${DELIVERY_API_IMAGE:-$IMAGE_REF}" --format '{{.Id}}')
actual=$(docker inspect "$container" --format '{{.Image}}')
test "$actual" = "$expected"

echo "PASS: network isolation"
echo "PASS: database persistence"
echo "PASS: image identity"
echo "PASS: regression checks"
