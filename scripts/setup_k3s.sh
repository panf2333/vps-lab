#!/usr/bin/env bash
set -euo pipefail

# Install k3s and basic middleware for a small Oracle VPS lab.
# Required env vars:
#   POSTGRES_PASSWORD
#   REDIS_PASSWORD
#   RABBITMQ_PASSWORD

: "${POSTGRES_PASSWORD:?set POSTGRES_PASSWORD}"
: "${REDIS_PASSWORD:?set REDIS_PASSWORD}"
: "${RABBITMQ_PASSWORD:?set RABBITMQ_PASSWORD}"

echo "Installing k3s..."
curl -sfL https://get.k3s.io | sh -
sudo chmod 600 /etc/rancher/k3s/k3s.yaml
export KUBECONFIG=/etc/rancher/k3s/k3s.yaml

echo "Waiting for node readiness..."
sudo k3s kubectl get nodes

echo "Installing Helm..."
if ! command -v helm >/dev/null 2>&1; then
  curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
fi

helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update

echo "Deploying PostgreSQL..."
helm upgrade --install postgres bitnami/postgresql \
  --set global.postgresql.auth.database=postgres \
  --set global.postgresql.auth.password="${POSTGRES_PASSWORD}" \
  --set primary.service.type=NodePort \
  --set primary.persistence.size=8Gi

echo "Deploying Redis..."
helm upgrade --install redis bitnami/redis \
  --set architecture=standalone \
  --set auth.password="${REDIS_PASSWORD}" \
  --set master.service.type=NodePort \
  --set master.persistence.size=8Gi

echo "Deploying RabbitMQ..."
helm upgrade --install rabbitmq bitnami/rabbitmq \
  --set auth.username=user \
  --set auth.password="${RABBITMQ_PASSWORD}" \
  --set service.type=NodePort \
  --set persistence.size=8Gi

kubectl get pods,svc

