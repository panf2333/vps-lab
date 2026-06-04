#!/usr/bin/env bash
set -euo pipefail

# Deploy or upgrade middleware on an existing k3s cluster.
# Required env vars:
#   POSTGRES_PASSWORD
#   REDIS_PASSWORD
#   RABBITMQ_PASSWORD

: "${POSTGRES_PASSWORD:?set POSTGRES_PASSWORD}"
: "${REDIS_PASSWORD:?set REDIS_PASSWORD}"
: "${RABBITMQ_PASSWORD:?set RABBITMQ_PASSWORD}"

export KUBECONFIG="${KUBECONFIG:-/etc/rancher/k3s/k3s.yaml}"

helm repo add bitnami https://charts.bitnami.com/bitnami >/dev/null 2>&1 || true
helm repo update

helm upgrade --install postgres bitnami/postgresql \
  --set global.postgresql.auth.database=postgres \
  --set global.postgresql.auth.password="${POSTGRES_PASSWORD}" \
  --set primary.service.type=NodePort \
  --set primary.persistence.size=8Gi

helm upgrade --install redis bitnami/redis \
  --set architecture=standalone \
  --set auth.password="${REDIS_PASSWORD}" \
  --set master.service.type=NodePort \
  --set master.persistence.size=8Gi

helm upgrade --install rabbitmq bitnami/rabbitmq \
  --set auth.username=user \
  --set auth.password="${RABBITMQ_PASSWORD}" \
  --set service.type=NodePort \
  --set persistence.size=8Gi

kubectl get svc | grep -E 'postgres|redis|rabbitmq'

