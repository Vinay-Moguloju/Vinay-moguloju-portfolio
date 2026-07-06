#!/usr/bin/env bash
# Forward Order API from Kubernetes to your laptop (Docker Desktop Mac workaround).
#
# Usage (from project root):
#   ./sre-lab/scripts/port-forward-qa.sh              # qa on localhost:8080
#   ./sre-lab/scripts/port-forward-qa.sh preprod    # preprod on localhost:8080
#   ./sre-lab/scripts/port-forward-qa.sh prod 8081  # prod on localhost:8081

set -euo pipefail

NAMESPACE="${1:-qa}"
LOCAL_PORT="${2:-8080}"

echo "Forwarding http://localhost:${LOCAL_PORT} -> order-api:8080 in namespace ${NAMESPACE}"
echo "Leave this terminal open. Press Ctrl+C to stop."
echo ""
kubectl port-forward -n "${NAMESPACE}" svc/order-api "${LOCAL_PORT}:8080"
