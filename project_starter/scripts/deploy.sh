#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

source scripts/release-common.sh

if [[ $# -ne 1 ]] || ! valid_image "$1"; then
    echo "ERROR: immutable GHCR digest required" >&2
    exit 64
fi

test ! -e .release-pending || {
    echo "ERROR: unfinished release operation"
    exit 1
}

candidate="$1"
previous=$(running_image)
valid_image "$previous"

printf 'previous=%s\ncandidate=%s\n' "$previous" "$candidate" \
    > .release-pending

if activate_image "$candidate"; then
    save_state "$candidate" "$previous"
    rm .release-pending
    echo "PASS: deployment completed"
else
    echo "Deployment failed, restoring previous image" >&2
    if activate_image "$previous"; then
        rm .release-pending
        echo "PASS: previous image restored"
    fi
    exit 1
fi
