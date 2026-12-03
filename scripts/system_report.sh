#!/usr/bin/env bash
set -euo pipefail

printf 'Ubuntu observer: '
hostname
uptime
free -m
df -h /
# Docker owns this service. Its foreground process should be Nginx.
if ! state=$(timeout 5 docker inspect --format '{{.State.Status}}' portfolio-p1-web); then
    echo 'Could not inspect the lab container.' >&2
    exit 1
fi
printf 'Container state: %s\n' "$state"
if [[ $state != running ]]; then
    exit 1
fi
if ! process=$(timeout 5 docker exec portfolio-p1-web cat /proc/1/comm); then
    echo 'Could not read the foreground process.' >&2
    exit 1
fi
printf 'Foreground process: %s\n' "$process"
if [[ $process != nginx ]]; then
    exit 1
fi
if ! body=$(curl --max-time 3 -fsS http://127.0.0.1:18081/); then
    echo 'HTTP probe failed.' >&2
    exit 1
fi
printf 'HTTP response: %s\n' "$body"
[[ $body == 'Portfolio Docker lab is healthy' ]]
