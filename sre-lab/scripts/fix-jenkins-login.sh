#!/usr/bin/env bash
# One-command fix when Jenkins login/unlock does not work.
# Wipes old Jenkins data and starts fresh with known credentials.
#
# Usage (from project root):
#   ./sre-lab/scripts/fix-jenkins-login.sh
#
# Then open http://localhost:8081 and log in:
#   Username: admin
#   Password: srelab123

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMPOSE_FILE="${ROOT_DIR}/jenkins/docker-compose.yml"

echo "==> Stopping Jenkins and deleting old data (this fixes broken login)"
docker compose -f "${COMPOSE_FILE}" down -v

echo "==> Rebuilding Jenkins image"
docker compose -f "${COMPOSE_FILE}" build --no-cache

echo "==> Starting registry (if needed)"
if ! docker ps --format '{{.Names}}' | grep -qx registry; then
  if docker ps -a --format '{{.Names}}' | grep -qx registry; then
    docker start registry
  else
    docker run -d -p 5001:5000 --restart unless-stopped --name registry registry:2
  fi
fi

echo "==> Starting Jenkins"
docker compose -f "${COMPOSE_FILE}" up -d

echo "==> Waiting for Jenkins (up to 2 minutes)..."
for i in $(seq 1 40); do
  if curl -sf http://localhost:8081/login >/dev/null 2>&1; then
    echo "    Jenkins web UI is responding"
    break
  fi
  sleep 3
done

# Give init.groovy time to create admin user
sleep 10

echo ""
if docker exec sre-lab-jenkins test -f /var/jenkins_home/secrets/initialAdminPassword 2>/dev/null; then
  echo "WARNING: Unlock wizard file still present."
  echo "If you see 'Unlock Jenkins' in the browser, run:"
  echo "  docker exec sre-lab-jenkins cat /var/jenkins_home/secrets/initialAdminPassword"
  echo "and paste that password (NOT srelab123)."
else
  echo "Setup wizard skipped. Use these credentials:"
  echo "  Username: admin"
  echo "  Password: srelab123"
fi

echo ""
echo "Open: http://localhost:8081"
echo "If login still fails, try: http://127.0.0.1:8081"
