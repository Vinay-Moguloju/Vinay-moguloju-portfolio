#!/usr/bin/env bash
# Phase 3 lab: simulate Postgres outage and observe readiness probe failures.
# Usage: ./sre-lab/scripts/simulate-db-outage.sh [namespace]

set -euo pipefail

NAMESPACE="${1:-qa}"
POSTGRES_DEPLOY="order-api-postgres"

echo "==> Scaling Postgres to 0 in namespace ${NAMESPACE}"
kubectl scale deployment/"${POSTGRES_DEPLOY}" -n "${NAMESPACE}" --replicas=0

echo "==> Waiting for API pods to fail readiness (up to 60s)"
for i in $(seq 1 12); do
  not_ready="$(kubectl get pods -n "${NAMESPACE}" -l app.kubernetes.io/component=api \
    -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.status.conditions[?(@.type=="Ready")].status}{"\n"}{end}' \
    | awk '$2 != "True" {print $1}' | wc -l | tr -d ' ')"
  echo "  check ${i}: pods not Ready = ${not_ready}"
  if [[ "${not_ready}" -gt 0 ]]; then
    break
  fi
  sleep 5
done

echo ""
echo "==> Pod status"
kubectl get pods -n "${NAMESPACE}" -l app.kubernetes.io/name=order-api

echo ""
echo "==> Sample pod events (readiness failures)"
POD="$(kubectl get pods -n "${NAMESPACE}" -l app.kubernetes.io/component=api -o jsonpath='{.items[0].metadata.name}')"
kubectl describe pod "${POD}" -n "${NAMESPACE}" | sed -n '/Events:/,$p'

echo ""
echo "==> Restoring Postgres"
kubectl scale deployment/"${POSTGRES_DEPLOY}" -n "${NAMESPACE}" --replicas=1
kubectl rollout status deployment/"${POSTGRES_DEPLOY}" -n "${NAMESPACE}" --timeout=120s
kubectl rollout status deployment/order-api -n "${NAMESPACE}" --timeout=180s

echo ""
echo "Recovery complete. Re-run smoke test when pods are Ready."
