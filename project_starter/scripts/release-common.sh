#!/usr/bin/env bash

valid_image() {
    [[ "$1" =~ ^ghcr\.io/[a-z0-9._/-]+@sha256:[a-f0-9]{64}$ ]]
}

running_image() {
    docker inspect --format '{{.Config.Image}}' \
        "$(docker compose ps -q delivery-api)"
}

activate_image() {
    local image="$1"
    local revision version expected actual

    valid_image "$image" || return 1
    docker pull "$image" || return 1

    revision=$(docker image inspect "$image" \
        --format '{{index .Config.Labels "org.opencontainers.image.revision"}}')

    version=$(docker image inspect "$image" \
        --format '{{index .Config.Labels "org.opencontainers.image.version"}}')

    [[ "$revision" =~ ^[a-f0-9]{40}$ ]] || return 1
    test -n "$version" || return 1

    export DELIVERY_API_IMAGE="$image"
    export GIT_SHA="$revision"
    export APP_VERSION="$version"
    export EXPECTED_GIT_SHA="$revision"

    docker compose up -d --no-build --no-deps \
        --force-recreate --wait --wait-timeout 120 delivery-api || return 1

    expected=$(docker image inspect "$image" --format '{{.Id}}')
    actual=$(docker inspect "$(docker compose ps -q delivery-api)" --format '{{.Image}}')

    test "$expected" = "$actual" || return 1
    bash scripts/regression.sh || return 1
}

save_state() {
    printf 'CURRENT_IMAGE=%s\nPREVIOUS_IMAGE=%s\n' "$1" "$2" \
        > .release-state.tmp
    mv .release-state.tmp .release-state
}
