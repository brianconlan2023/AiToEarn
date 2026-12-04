#!/usr/bin/env bash
# One-shot install/update on the Hetzner host. Run from anywhere: bash deploy/hetzner/install.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
[[ -f "$HERE/.env" ]] || bash "$HERE/setup-secrets.sh"
bash "$HERE/render-config.sh"
cd "$ROOT"
DC=(docker compose --env-file "$HERE/.env" -f "$HERE/docker-compose.hetzner.yml" --project-directory "$ROOT" -p aitoearn)
"${DC[@]}" config -q
"${DC[@]}" pull
"${DC[@]}" up -d
echo "Waiting for nginx to report healthy..."
for i in $(seq 1 60); do
  s=$(docker inspect -f '{{.State.Health.Status}}' aitoearn-nginx 2>/dev/null || echo starting)
  [[ $s == healthy ]] && break; sleep 10
done
"${DC[@]}" ps
source "$HERE/.env"
curl -fsS -o /dev/null -w "Web app HTTP %{http_code}\n" "http://127.0.0.1:${WEB_PORT:-8095}/"
