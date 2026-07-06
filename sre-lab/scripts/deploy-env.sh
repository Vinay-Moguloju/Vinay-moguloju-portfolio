#!/usr/bin/env bash
# Deploy Order API to qa, preprod, or prod using environment-specific Helm values.
#
# Usage (from project root):
#   ./sre-lab/scripts/deploy-env.sh qa
#   ./sre-lab/scripts/deploy-env.sh preprod
#   ./sre-lab/scripts/deploy-env.sh prod

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHART_DIR="${ROOT_DIR}/k8s/order-api"
RELEASE_NAME="order-api"
ENV="${1:-}"

if [[ -z "${ENV}" ]]; then
  echo "Usage: $0 <qa|preprod|prod>"
  exit 1
fi

case "${ENV}" in
  qa|preprod|prod) ;;
  *)
    echo "ERROR: environment must be qa, preprod, or prod"
    exit 1
    ;;
esac

VALUES_FILE="${CHART_DIR}/values-${ENV}.yaml"
NAMESPACE="${ENV}"

if [[ ! -f "${VALUES_FILE}" ]]; then
  echo "ERROR: missing values file ${VALUES_FILE}"
  exit 1
fi

if ! kubectl config current-context >/dev/null 2>&1; then
  echo "ERROR: No Kubernetes context. Enable Kubernetes in Docker Desktop, then retry."
  exit 1
fi

if ! docker image inspect order-api:local >/dev/null 2>&1; then
  echo "==> Building order-api:local image"
  docker compose -f "${ROOT_DIR}/order-api/docker-compose.yml" build order-api
fi

echo "==> Deploying ${RELEASE_NAME} to namespace ${NAMESPACE} (${ENV})"
helm upgrade --install "${RELEASE_NAME}" "${CHART_DIR}" \
  --namespace "${NAMESPACE}" \
  --create-namespace \
  -f "${CHART_DIR}/values.yaml" \
  -f "${VALUES_FILE}" \
  --wait \
  --timeout 5m

echo ""
echo "==> Pods"
kubectl get pods -n "${NAMESPACE}" -l app.kubernetes.io/name=order-api

echo ""
echo "==> Services"
kubectl get svc -n "${NAMESPACE}" -l app.kubernetes.io/name=order-api

NODE_PORT="$(kubectl get svc -n "${NAMESPACE}" order-api -o jsonpath='{.spec.ports[0].nodePort}' 2>/dev/null || true)"
echo ""
echo "Environment: ${ENV}"
echo "Namespace:   ${NAMESPACE}"
echo "Replicas:    $(kubectl get deploy -n "${NAMESPACE}" order-api -o jsonpath='{.spec.replicas}' 2>/dev/null || echo '?')"
if [[ -n "${NODE_PORT}" ]]; then
  echo "NodePort:    ${NODE_PORT} (may not work on Docker Desktop Mac)"
fi
echo ""
echo "Access API (recommended on Mac):"
echo "  Terminal 1: ./sre-lab/scripts/port-forward-qa.sh ${NAMESPACE} 8080"
echo "  Terminal 2: ./sre-lab/scripts/smoke-test.sh http://localhost:8080"
