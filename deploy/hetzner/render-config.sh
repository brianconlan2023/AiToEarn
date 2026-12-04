#!/usr/bin/env bash
# Builds deploy/hetzner/rendered/*.config.yaml from the repo's config.yaml files, filling in secrets from .env.
# The rendered files hold secrets, so they are git-ignored and chmod 600.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"
set -a; source "$HERE/.env"; set +a
for v in JWT_SECRET INTERNAL_TOKEN MONGO_PASSWORD REDIS_PASSWORD RUSTFS_ACCESS_KEY RUSTFS_SECRET_KEY PUBLIC_URL ASSETS_URL; do
  [[ -n "${!v:-}" ]] || { echo "Missing $v in .env"; exit 1; }
done
HOST=$(echo "$PUBLIC_URL" | sed -E 's#^https?://##; s#[:/].*##')
mkdir -p "$HERE/rendered"; chmod 700 "$HERE/rendered"
render() { # service
  local src="$ROOT/project/aitoearn-backend/apps/$1/config/config.yaml" out="$HERE/rendered/$1.config.yaml"
  ( umask 077
    sed -E \
      -e "s|^(\s*)secret: ''|\1secret: '$JWT_SECRET'|" \
      -e "s|^(\s*)internalToken: ''|\1internalToken: '$INTERNAL_TOKEN'|" \
      -e "/^aiClient:/,/^[a-zA-Z]/ s|^(\s*)token: ''|\1token: '$INTERNAL_TOKEN'|" \
      -e "s|^(\s*)password: password\s*$|\1password: $REDIS_PASSWORD|" \
      -e "s|admin:password@|admin:$MONGO_PASSWORD@|g" \
      -e "s|^(\s*)accessKeyId: rustfsadmin|\1accessKeyId: $RUSTFS_ACCESS_KEY|" \
      -e "s|^(\s*)secretAccessKey: rustfsadmin|\1secretAccessKey: $RUSTFS_SECRET_KEY|" \
      -e "s|http://localhost:8080|$PUBLIC_URL|g" \
      -e "s|http://localhost:9000|$ASSETS_URL|g" \
      -e "s|https://localhost/|$PUBLIC_URL/|g" \
      -e "s|^appDomain: .*|appDomain: $HOST|" \
      "$src" > "$out" )
  # Fail loudly if any default credential survived
  if grep -nE "password: password|admin:password@|rustfsadmin|secret: ''|internalToken: ''" "$out"; then
    echo "Default credentials left in $out"; exit 1; fi
  echo "Rendered $out"
}
render aitoearn-server
render aitoearn-ai
