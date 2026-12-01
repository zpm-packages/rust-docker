#!/bin/sh
set -eu

if [ -z "${APP_KEY:-}" ]; then
    key_file=storage/app-key
    if [ ! -s "$key_file" ]; then
        temporary_key=$(mktemp "${key_file}.XXXXXX")
        trap 'rm -f "$temporary_key"' EXIT
        laravel-app key:generate --show > "$temporary_key"
        ln "$temporary_key" "$key_file" || [ -s "$key_file" ]
        rm -f "$temporary_key"
        trap - EXIT
    fi
    APP_KEY=$(cat "$key_file")
    export APP_KEY
fi

if [ "${1:-}" = serve ] && [ "${DOCKER_RUN_MIGRATIONS:-true}" = true ]; then
    laravel-app migrate --no-interaction
fi

exec laravel-app "$@"
