#!/usr/bin/env bash
# Reset Jenkins to a clean state with known login (skips unlock wizard).
#
# Usage (from project root):
#   ./sre-lab/scripts/reset-jenkins.sh
#   ./sre-lab/scripts/start-jenkins.sh
#
# Login after reset:
#   URL:      http://localhost:8081
#   Username: admin
#   Password: srelab123

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "==> Stopping Jenkins and removing its data volume"
docker compose -f "${ROOT_DIR}/jenkins/docker-compose.yml" down -v

echo ""
echo "Done. Now run:"
echo "  ./sre-lab/scripts/start-jenkins.sh"
echo ""
echo "Then log in at http://localhost:8081"
echo "  Username: admin"
echo "  Password: srelab123"
