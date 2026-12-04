#!/usr/bin/env bash
# Asks for each AiToEarn secret in a hidden prompt and saves them to deploy/hetzner/.env (chmod 600, git-ignored).
# Nothing is echoed to the screen or written to shell history.
set -euo pipefail
cd "$(dirname "$0")"
ENV_FILE=.env
if [[ -f $ENV_FILE ]]; then
  read -r -p ".env already exists. Overwrite it? [y/N] " ans
  [[ ${ans:-N} =~ ^[Yy]$ ]] || { echo "Kept existing .env"; exit 0; }
fi

ask() { # name, min length, description
  local name=$1 min=$2 desc=$3 v1 v2
  while true; do
    read -r -s -p "$desc ($name, letters/digits only, min $min chars): " v1; echo
    read -r -s -p "Repeat $name: " v2; echo
    if [[ "$v1" != "$v2" ]]; then echo "  Didn't match, try again."; continue; fi
    if [[ ! "$v1" =~ ^[A-Za-z0-9]+$ ]]; then echo "  Letters and digits only (keeps URIs and YAML safe)."; continue; fi
    if (( ${#v1} < min )); then echo "  Too short."; continue; fi
    printf -v "$name" '%s' "$v1"; break
  done
}

ask JWT_SECRET      32 "Login token signing key"
ask INTERNAL_TOKEN  32 "Service-to-service token"
ask MONGO_PASSWORD  16 "MongoDB admin password"
ask REDIS_PASSWORD  16 "Redis password"
ask RUSTFS_ACCESS_KEY 8 "File storage access key"
ask RUSTFS_SECRET_KEY 16 "File storage secret key"

umask 077
cat > "$ENV_FILE" <<ENV
JWT_SECRET=$JWT_SECRET
INTERNAL_TOKEN=$INTERNAL_TOKEN
MONGO_PASSWORD=$MONGO_PASSWORD
REDIS_PASSWORD=$REDIS_PASSWORD
RUSTFS_ACCESS_KEY=$RUSTFS_ACCESS_KEY
RUSTFS_SECRET_KEY=$RUSTFS_SECRET_KEY
BIND_ADDR=127.0.0.1
WEB_PORT=8095
ASSETS_PORT=9095
PUBLIC_URL=http://localhost:8095
ASSETS_URL=http://localhost:9095
ENV
chmod 600 "$ENV_FILE"
echo "Saved $(pwd)/$ENV_FILE (owner-only)."
