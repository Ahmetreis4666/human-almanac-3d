// Headless Chrome test for the interactive viewer (assets/viewer).
// Requires the dev server running (node tool/serve_viewer.mjs) and
// puppeteer-core installed in tool/.
import fs from 'node:fs';
import puppeteer from 'puppeteer-core';

const candidates = [
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Google/Chrome/Application/chrome.exe',
  'C:/Program Files/Chromium/Application/chrome.exe',
  process.env.LOCALAPPDATA + '/Google/Chrome/Application/chrome.exe',
];
const chromePath = candidates.find((p) => p && fs.existsSync(p));
if (!chromePath) {
  console.error('Chrome not found in common paths');
  process.exit(1);
}
console.log('Chrome:', chromePath);

const browser = await puppeteer.launch({
  executablePath: chromePath,
  headless: 'new',
  args: ['--no-sandbox', '--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'],
});
const page = await browser.newPage();
await page.setViewport({ width: 960, height: 720 });

const consoleErrors = [];
page.on('console', (m) => {
  if (m.type() === 'error') consoleErrors.push(m.text());
});
page.on('pageerror', (e) => consoleErrors.push('PAGEERROR: ' + e.message));

await page.goto('http://localhost:8080/test_viewer.html', { waitUntil: 'networkidle2', timeout: 60000 });
await page.waitForFunction(
  () => document.getElementById('out').textContent.includes('loaded'),
  { timeout: 30000 },
);
console.log('Model loaded OK');

const debug = await page.evaluate(() => window.__debugInfo());
console.log('DEBUG:', debug);

const rect = await page.evaluate(() => {
  const c = document.querySelector('#container canvas');
  const r = c.getBoundingClientRect();
  return { x: r.x, y: r.y, w: r.width, h: r.height };
});

async function clickAndRead(cx, cy, label) {
  await page.mouse.click(rect.x + rect.w * cx, rect.y + rect.h * cy);
  await new Promise((r) => setTimeout(r, 400));
  const out = await page.evaluate(() => document.getElementById('out').textContent);
  console.log(`${label}: ${out}`);
  return out;
}

async function clickAt(cx, cy) {
  await page.mouse.click(rect.x + rect.w * cx, rect.y + rect.h * cy);
  await new Promise((r) => setTimeout(r, 300));
  const log = await page.evaluate(() => (window.__log || []).slice(-3));
  console.log('  log tail:', JSON.stringify(log));
}

// Grid scan: which bones are pickable across the body?
const grid = [];
for (let row = 0; row < 5; row++) {
  const cy = 0.18 + row * 0.14; // 0.18 -> 0.74
  const line = [];
  for (let col = 0; col < 5; col++) {
    const cx = 0.25 + col * 0.125; // 0.25 -> 0.75
    await page.mouse.click(rect.x + rect.w * cx, rect.y + rect.h * cy);
    await new Promise((r) => setTimeout(r, 200));
    const log = await page.evaluate(() => (window.__log || []).slice(-1)[0] || '');
    const m = log.match(/"name":"([^"]+)"/);
    line.push(m ? m[1].replace(/^(left|right)_/, (s) => s[0]) : '·');
  }
  grid.push(line.join(' | '));
}
console.log('PICK GRID (L/R prefixes collapsed):');
grid.forEach((l) => console.log('  ' + l));

console.log('\nConsole errors:', consoleErrors.length ? consoleErrors : 'none');
await browser.close();
