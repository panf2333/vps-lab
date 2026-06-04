# Oracle VPS / k3s GitHub Upload Inventory

Source host: `ubuntu@REDACTED_ORACLE_VPS_IP`

This inventory classifies files found under `/home/ubuntu` on the Oracle VPS and notes whether they are safe to upload to GitHub as-is.

## Recommended Repository Shape

```text
oracle-vps-k3s/
  README.md
  scripts/
    setup_k3s.sh
    deploy_middleware.sh
  k8s/
    browser/
      novnc-chromium.yaml
      cloudflared.example.yaml
      chromium-proxy.yaml
    middleware/
      rabbitmq.example.yaml
      postgres-values.example.yaml
      redis-values.example.yaml
    hermes/
      hermes-agent-full.example.yaml
    proxy/
      xray-reality.example.yaml
      xray-client-test.example.yaml
    traefik/
      traefik-svc-backup.yaml
  templates/
    generate-subscriptions-fixed.sh
    clash-verge.example.yaml
  .gitignore
```

## Safe To Upload After Minor Cleanup

These files are useful infrastructure references, but still need placeholder passwords before publishing.

| Remote file | Status | Notes |
| --- | --- | --- |
| `/home/ubuntu/setup_k3s.sh` | template-worthy | Original contained default middleware passwords. This repo version replaces them with env vars. |
| `/home/ubuntu/deploy_middleware.sh` | template-worthy | Original contained default passwords. This repo version replaces them with env vars. |
| `/home/ubuntu/traefik-svc-backup.yaml` | mostly safe | Kubernetes service backup; remove `creationTimestamp`, `resourceVersion`, `uid`, `status`, and cluster IPs if publishing as a reusable manifest. |
| `/home/ubuntu/k3s/hermes-agent-full.yaml` | needs password placeholder | Contains `HERMES_WEBUI_PASSWORD=ChangeMe123`. Upload only as `.example.yaml`. |

## Do Not Upload As-Is

These contain live credentials, proxy secrets, private keys, or share links.

| Remote file | Why not public |
| --- | --- |
| `/home/ubuntu/clash-verge.yaml` | Contains live server IP, VLESS UUID, Reality public key, short ID. |
| `/home/ubuntu/v2rayng-share-link.txt` | Contains full live VLESS share link. |
| `/home/ubuntu/xray-client-test.yaml` | Contains live VLESS UUID, server IP, public key, short ID. |
| `/home/ubuntu/xray-reality.yaml` | Contains live Reality private key and client UUID. |
| `/home/ubuntu/k3s/rabbitmq.yaml` | Contains live RabbitMQ username/password. |
| `/home/ubuntu/generate-subscriptions-fixed.sh` | Reads secrets from `/opt/oracle-proxy-stack/stack.env` and renders live proxy subscription material. Upload only as a sanitized template. |
| `/home/ubuntu/.acme.sh/*` | ACME account/cert material. Never publish. |
| `/home/ubuntu/.claude*`, `/home/ubuntu/.cc-switch/*` | Tool settings/history; may contain local account or usage data. Do not publish. |
| `/home/ubuntu/.bash_history` | Command history may contain secrets. Do not publish. |
| `/home/ubuntu/.ssh/authorized_keys` | Public SSH keys are still identity material. Do not publish unless intentionally documenting. |

## Already Represented Locally

These manifests already exist in this local Codex workspace and are safer starting points than copying from the VPS:

| Local file | Purpose |
| --- | --- |
| `novnc-chromium.yaml` | Browser namespace, Chromium web desktop, PVC, NodePort service. |
| `cloudflared.yaml` | Cloudflare Tunnel deployment using token secret. Do not publish live token. |
| `chromium-proxy.yaml` | Nginx proxy for Chromium and `/downloads/`, includes basic auth hash and should be sanitized before public upload. |

## Current Deployed Components

Read-only check on the VPS k3s cluster showed:

| Namespace | Component | Status |
| --- | --- | --- |
| `browser` | `chromium`, `chromium-proxy`, `cloudflared` | deployed |
| `proxy` | `xray-reality` | deployed |
| `hermes` | `hermes-agent` | deployed |
| `default` | `postgres-postgresql`, `redis-master`, `rabbitmq` | deployed |
| `kube-system` | `traefik`, `coredns`, `metrics-server`, `local-path-provisioner` | deployed by k3s |

## Sanitization Rules Before GitHub

- Replace all passwords with `${PASSWORD}` or Kubernetes Secret references.
- Replace proxy UUIDs, Reality keys, short IDs, share links, and domains/IPs with placeholders.
- Remove Kubernetes runtime metadata: `uid`, `resourceVersion`, `creationTimestamp`, `status`, `managedFields`.
- Prefer `.example.yaml` for manifests requiring secrets.
- Add a `.gitignore` that excludes `.env`, `*.secret.yaml`, `*share-link*`, kubeconfigs, ACME files, and generated subscription output.
