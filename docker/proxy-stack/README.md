# Docker Proxy Stack

Docker Compose template for a small VPS proxy stack:

- `sing-box` with VLESS Reality, Hysteria2, and Trojan inbounds.
- `nginx` serving generated Clash and v2rayNG subscription files.

## Setup

```bash
cp stack.env.example stack.env
vim stack.env

mkdir -p certs subscriptions

# Put TLS certs here for Hysteria2/Trojan:
# certs/fullchain.pem
# certs/privkey.pem

./generate-subscriptions.sh
docker compose up -d
```

## Secrets

Never commit `stack.env`, generated `config/sing-box.json`, real certs, or generated subscription files.

