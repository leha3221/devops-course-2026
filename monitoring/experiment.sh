#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
docker compose config -q
docker compose up -d
sleep 90
docker stats --no-stream monitoring-demo
docker compose exec -T -d demo python -c '
import time
buf = bytearray(64 * 1024 * 1024)
for i in range(0, len(buf), 4096):
    buf[i] = 1
end = time.monotonic() + 120
while time.monotonic() < end:
    pass'
sleep 60
docker stats --no-stream monitoring-demo
sleep 150
docker stats --no-stream monitoring-demo
trap 'docker compose start node-exporter' EXIT
docker compose stop node-exporter
sleep 60
docker compose ps -a
docker compose start node-exporter
trap - EXIT
sleep 45
curl -fsSG http://127.0.0.1:9090/api/v1/query --data-urlencode 'query=up'
