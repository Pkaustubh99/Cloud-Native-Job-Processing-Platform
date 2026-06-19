#!/usr/bin/env node
/**
 * Render physician metrics HTML to a styled PDF (with background colors).
 */
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import puppeteer from 'puppeteer';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = resolve(__dirname, '..');
const src = join(root, 'docs/test_metrics_physician.md');
const css = join(root, 'docs/templates/test_metrics_physician.css');
const out = join(root, 'docs/test_metrics_physician.pdf');

const workDir = mkdtempSync(join(tmpdir(), 'cognitive-kiosk-metrics-'));
const htmlPath = join(workDir, 'metrics.html');

try {
  const pandoc = spawnSync(
    'pandoc',
    [
      src,
      '--from',
      'markdown',
      '--to',
      'html5',
      '--standalone',
      '--css',
      css,
      '--output',
      htmlPath,
    ],
    { encoding: 'utf8' },
  );

  if (pandoc.status !== 0) {
    console.error(pandoc.stderr || pandoc.stdout || 'pandoc failed');
    process.exit(1);
  }

  const cssText = readFileSync(css, 'utf8');
  let body = readFileSync(htmlPath, 'utf8');
  const bodyMatch = body.match(/<body[^>]*>([\s\S]*)<\/body>/i);
  if (!bodyMatch) {
    console.error('Could not find <body> in pandoc output');
    process.exit(1);
  }

  let inner = bodyMatch[1]
    .replace(/<header id="title-block-header">[\s\S]*?<\/header>/i, '')
    .trim();

  const page = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8"/>
  <title>Cognitive Kiosk Test Results Reference</title>
  <style>${cssText}</style>
</head>
<body>
  <header class="doc-header">
    <h1>Cognitive Kiosk Test Results Reference</h1>
    <p class="subtitle">Guide for clinicians</p>
    <p class="meta">June 2026</p>
  </header>
  <main>${inner}</main>
  <footer class="doc-footer">
    Cognitive Kiosk · For clinical reference when reviewing session results on the physician dashboard.
  </footer>
</body>
</html>`;

  writeFileSync(htmlPath, page, 'utf8');

  const chromePath =
    process.env.CHROME_PATH ||
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

  const browser = await puppeteer.launch({
    headless: true,
    executablePath: chromePath,
    args: ['--no-sandbox', '--disable-setuid-sandbox'],
  });

  try {
    const tab = await browser.newPage();
    await tab.goto(`file://${htmlPath}`, { waitUntil: 'networkidle0' });
    await tab.pdf({
      path: out,
      format: 'A4',
      printBackground: true,
      preferCSSPageSize: true,
      margin: { top: '18mm', right: '16mm', bottom: '22mm', left: '16mm' },
    });
  } finally {
    await browser.close();
  }

  console.log(`Wrote ${out}`);
} finally {
  rmSync(workDir, { recursive: true, force: true });
}
