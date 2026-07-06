#!/usr/bin/env bash
# Start local registry (if needed) and Jenkins for SRE lab Phase 5.
#
# Usage (from project root):
#   ./sre-lab/scripts/start-jenkins.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! docker info >/dev/null 2>&1; then
  echo "ERROR: Docker is not running. Start Docker Desktop first."
  exit 1
fi

if ! docker ps -a --format '{{.Names}}' | grep -qx registry; then
  echo "==> Starting local registry on localhost:5001"
  docker run -d -p 5001:5000 --restart unless-stopped --name registry registry:2
elif ! docker ps --format '{{.Names}}' | grep -qx registry; then
  echo "==> Starting existing registry container"
  docker start registry
else
  echo "==> Local registry already running on localhost:5001"
fi

echo "==> Building and starting Jenkins (UI: http://localhost:8081)"
docker compose -f "${ROOT_DIR}/jenkins/docker-compose.yml" up -d --build

echo ""
echo "Waiting for Jenkins to start..."
for i in $(seq 1 30); do
  if curl -sf http://localhost:8081/login >/dev/null 2>&1; then
    echo "Jenkins is up."
    break
  fi
  sleep 3
done

echo ""
echo "=============================================="
echo " Jenkins URL:  http://localhost:8081"
echo " Login:        admin / srelab123"
echo " Registry:     localhost:5001"
echo "=============================================="
echo ""
echo "No unlock wizard — log in directly with the credentials above."
echo ""
echo "Create pipeline job:"
echo "  5. Pipeline -> Definition: Pipeline script from SCM"
echo "       SCM: Git"
echo "       Repository URL: <your GitHub repo URL>"
echo "       Branch: */master  (or */main)"
echo "       Script Path: sre-lab/jenkins/Jenkinsfile"
echo "  6. Save -> Build Now"
echo ""
echo "If docker push fails, add insecure registry in Docker Desktop:"
echo "  Settings -> Docker Engine -> add:"
echo '  "insecure-registries": ["localhost:5001"]'
echo ""
echo "Verify image after green build:"
echo "  curl http://localhost:5001/v2/_catalog"
