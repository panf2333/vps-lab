# VPS Lab

Reusable scripts, Kubernetes manifests, and infrastructure templates for VPS experiments.

## Contents

- `scripts/`: k3s and middleware setup scripts.
- `k8s/browser/`: Chromium/noVNC and Cloudflare Tunnel manifests.
- `k8s/middleware/`: PostgreSQL, Redis, RabbitMQ manifests or Helm values.
- `k8s/hermes/`: Hermes Agent manifests.
- `k8s/proxy/`: sanitized proxy examples only.
- `k8s/traefik/`: Traefik service references.
- `templates/`: generated config templates.
- `INVENTORY.md`: source file classification and sanitization notes.

## Security

Do not commit live secrets, proxy share links, private keys, kubeconfigs, ACME files, or real passwords.
Use `.example.yaml` files with placeholders and create real secrets out of band.

