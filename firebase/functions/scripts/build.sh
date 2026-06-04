#!/usr/bin/env bash
# Run from repo root via firebase.json predeploy (avoids RESOURCE_DIR trailing-space bug).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
exec ./node_modules/.bin/tsc
