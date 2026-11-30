#!/usr/bin/env node
// Syntax-only validation for the browser UI, demo server, Playwright tests and settings inline scripts.
const fs = require('fs');
const path = require('path');
const os = require('os');
const { execFileSync } = require('child_process');
const root = path.resolve(__dirname, '..');
const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'smart-phoenix-js-'));
let checked = 0;
function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const file = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(file);
    else if (file.endsWith('.js')) check(file, fs.readFileSync(file, 'utf8'));
  }
}
function check(file, source) {
  const dest = path.join(temp, `syntax-${checked++}.mjs`);
  fs.writeFileSync(dest, source);
  execFileSync(process.execPath, ['--check', dest], { stdio: 'inherit' });
}
try {
  walk(path.join(root, 'android/app/src/main/assets/www'));
  walk(path.join(root, 'tools/pages'));
  walk(path.join(root, 'tools/ui-tests'));
  const html = fs.readFileSync(path.join(root, 'agent/SmartPhoenix.Agent/settings.html'), 'utf8');
  for (const match of html.matchAll(/<script[^>]*>([\s\S]*?)<\/script>/gi)) {
    if (match[1].trim()) check('settings inline script', match[1]);
  }
  console.log(`PASS: syntax checked ${checked} JavaScript sources`);
} finally {
  fs.rmSync(temp, { recursive: true, force: true });
}
