# AiToEarn on the Hetzner server

Self-hosted AiToEarn, hardened for a public server.

What's different from the stock `docker-compose.yml`:
- Every password and key comes from `deploy/hetzner/.env`. You type them into hidden prompts. The file is chmod 600 and never committed.
- MongoDB, Redis and file storage get no public ports.
- The web app listens on `127.0.0.1:8095` only. AiToEarn logs every visitor in as Admin, so it must not face the internet.
- Every container has a hard memory cap (about 2 GB in total), so it can never starve the live apps.
- Port 8095 replaces 8080, which Coolify's Traefik already uses.

## Install / update
```bash
git clone https://github.com/brianconlan2023/AiToEarn.git /opt/aitoearn
cd /opt/aitoearn
bash deploy/hetzner/install.sh     # asks for secrets the first time, then pulls and starts everything
```

## Open it from your PC
```bash
ssh -L 8095:localhost:8095 -L 9095:localhost:9095 root@<server-ip>
```
Then browse to http://localhost:8095.

## Day to day
```bash
DC="docker compose --env-file deploy/hetzner/.env -f deploy/hetzner/docker-compose.hetzner.yml --project-directory . -p aitoearn"
$DC ps        # status
$DC logs -f aitoearn-server
$DC down      # stop (data volumes are kept)
```
