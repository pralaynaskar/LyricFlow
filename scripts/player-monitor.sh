#!/usr/bin/env bash

set -u

SERVICE="lyricflow.service"

while true; do
    IS_PLAYING=0

    while IFS= read -r player; do
        [ -z "$player" ] && continue

        status=$(playerctl -p "$player" status 2>/dev/null || true)

        if [[ "$status" == "Playing" ]]; then
            IS_PLAYING=1
            break
        fi
    done < <(playerctl -l 2>/dev/null || true)

    if [[ "$IS_PLAYING" -eq 1 ]]; then
        if ! systemctl --user is-active --quiet "$SERVICE"; then
            systemctl --user start "$SERVICE"
        fi
    else
        if systemctl --user is-active --quiet "$SERVICE"; then
            systemctl --user stop "$SERVICE"
        fi
    fi

    sleep 3
done
