#!/usr/bin/env bash
# Rebuild Jenkins image after Dockerfile/Jenkinsfile fixes.
# Usage: ./sre-lab/scripts/rebuild-jenkins.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "==> Rebuilding Jenkins (Docker CLI fix)"
docker compose -f "${ROOT_DIR}/jenkins/docker-compose.yml" up -d --build

echo ""
echo "Wait ~30 seconds, then open http://localhost:8081"
echo "Run order-api-ci -> Build Now"
