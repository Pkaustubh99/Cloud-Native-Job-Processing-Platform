#!/usr/bin/env bash
# Generate physician-facing PDF from docs/test_metrics_physician.md
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if ! command -v pandoc >/dev/null 2>&1; then
  echo "Error: pandoc is required. Install with: brew install pandoc" >&2
  exit 1
fi

if ! command -v node >/dev/null 2>&1; then
  echo "Error: Node.js is required for PDF rendering." >&2
  exit 1
fi

if [[ ! -d "$SCRIPT_DIR/node_modules/puppeteer" ]]; then
  echo "Installing puppeteer (one-time)..."
  npm install --prefix "$SCRIPT_DIR" --silent
fi

node "$SCRIPT_DIR/generate_test_metrics_pdf.mjs"
