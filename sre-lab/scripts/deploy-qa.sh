#!/usr/bin/env bash
# Deploy Order API Helm chart to qa (wrapper for deploy-env.sh).
# Usage: ./sre-lab/scripts/deploy-qa.sh

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "${SCRIPT_DIR}/deploy-env.sh" qa
