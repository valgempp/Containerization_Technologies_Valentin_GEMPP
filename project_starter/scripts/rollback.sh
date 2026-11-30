#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

source scripts/release-common.sh
source .release-state

valid_image "$CURRENT_IMAGE"
valid_image "$PREVIOUS_IMAGE"

test ! -e .release-pending
test "$(running_image)" = "$CURRENT_IMAGE"

printf 'current=%s\nrollback=%s\n' "$CURRENT_IMAGE" "$PREVIOUS_IMAGE" \
    > .release-pending

if activate_image "$PREVIOUS_IMAGE"; then
    save_state "$PREVIOUS_IMAGE" "$CURRENT_IMAGE"
    rm .release-pending
    echo "PASS: rollback completed"
else
    echo "ERROR: rollback failed; review pending state" >&2
    exit 1
fi
