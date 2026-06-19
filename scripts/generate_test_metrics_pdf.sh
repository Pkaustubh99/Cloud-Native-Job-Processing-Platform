#!/usr/bin/env bash
# Generate physician-facing PDF from docs/test_metrics_physician.md
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/docs/test_metrics_physician.md"
CSS="$ROOT/docs/templates/test_metrics_physician.css"
OUT="$ROOT/docs/test_metrics_physician.pdf"
HTML="$(mktemp -t mindcheck-metrics.XXXXXX.html)"

cleanup() {
  rm -f "$HTML"
}
trap cleanup EXIT

if ! command -v pandoc >/dev/null 2>&1; then
  echo "Error: pandoc is required. Install with: brew install pandoc" >&2
  exit 1
fi

CHROME=""
for candidate in \
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  "/Applications/Chromium.app/Contents/MacOS/Chromium" \
  "google-chrome" \
  "chromium"; do
  if command -v "$candidate" >/dev/null 2>&1 || [[ -x "$candidate" ]]; then
    CHROME="$candidate"
    break
  fi
done

if [[ -z "$CHROME" ]]; then
  echo "Error: Chrome or Chromium is required for PDF export." >&2
  exit 1
fi

pandoc "$SRC" \
  --from markdown \
  --to html5 \
  --standalone \
  --css "$CSS" \
  --metadata title="MindCheck Test Results Reference" \
  --output "$HTML"

python3 - "$HTML" "$CSS" <<'PY'
import sys
from pathlib import Path

html_path = Path(sys.argv[1])
css_path = Path(sys.argv[2])
html = html_path.read_text(encoding="utf-8")
css = css_path.read_text(encoding="utf-8")

body_start = html.find("<body>")
body_end = html.find("</body>")
if body_start == -1 or body_end == -1:
    raise SystemExit("Could not find <body> in generated HTML")

inner = html[body_start + len("<body>") : body_end].strip()
wrapped = f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8"/>
  <title>MindCheck Test Results Reference</title>
  <style>{css}</style>
</head>
<body>
  <header class="doc-header">
    <h1>MindCheck Test Results Reference</h1>
    <p class="subtitle">Guide for clinicians</p>
    <p class="meta">Generated from kiosk session metrics · June 2026</p>
  </header>
  <main>
{inner}
  </main>
  <footer class="doc-footer">
    MindCheck · For clinical reference when reviewing session results on the physician dashboard.
  </footer>
</body>
</html>
"""
html_path.write_text(wrapped, encoding="utf-8")
PY

"$CHROME" \
  --headless=new \
  --disable-gpu \
  --no-pdf-header-footer \
  --print-to-pdf="$OUT" \
  "file://$HTML"

echo "Wrote $OUT"
