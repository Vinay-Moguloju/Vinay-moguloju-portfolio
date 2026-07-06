#!/usr/bin/env bash
# Post-deploy smoke test for Order API (Phase 2+).
# Usage: ./sre-lab/scripts/smoke-test.sh [base-url]
# Example: ./sre-lab/scripts/smoke-test.sh http://localhost:8080

set -euo pipefail

BASE_URL="${1:-http://localhost:8080}"
MAX_LATENCY_MS="${SMOKE_MAX_LATENCY_MS:-2000}"

echo "==> Smoke test target: ${BASE_URL}"

echo "==> Liveness probe"
liveness_body="$(curl -sf "${BASE_URL}/actuator/health/liveness")"
echo "${liveness_body}" | grep -q '"status":"UP"'

echo "==> Readiness probe"
readiness_body="$(curl -sf "${BASE_URL}/actuator/health/readiness")"
echo "${readiness_body}" | grep -q '"status":"UP"'

echo "==> Create order"
create_response="$(
  curl -sf -X POST "${BASE_URL}/api/orders" \
    -H 'Content-Type: application/json' \
    -d '{"productName":"Smoke Test Item","quantity":1}' \
    -w '\n%{time_total}'
)"

create_body="$(echo "${create_response}" | sed '$d')"
create_seconds="$(echo "${create_response}" | tail -n 1)"
create_ms="$(awk "BEGIN {printf \"%.0f\", ${create_seconds} * 1000}")"

order_id="$(echo "${create_body}" | jq -r '.id')"
if [[ -z "${order_id}" || "${order_id}" == "null" ]]; then
  echo "ERROR: create order did not return an id"
  echo "${create_body}"
  exit 1
fi

echo "    order id: ${order_id} (${create_ms}ms)"
if [[ "${create_ms}" -gt "${MAX_LATENCY_MS}" ]]; then
  echo "ERROR: create order took ${create_ms}ms (max ${MAX_LATENCY_MS}ms)"
  exit 1
fi

echo "==> Get order"
get_body="$(curl -sf "${BASE_URL}/api/orders/${order_id}")"
echo "${get_body}" | grep -q 'Smoke Test Item'

echo "==> Prometheus metrics"
curl -sf "${BASE_URL}/actuator/prometheus" | grep -q 'jvm_memory_used_bytes'

echo ""
echo "All smoke tests passed."
