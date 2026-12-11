// Headless Chrome test for the layered anatomy viewer.
// Requires: node tool/serve_viewer.mjs  (http://localhost:8080)
//           puppeteer-core installed in tool/
//
// Verifies:
//  1. Draco-compressed GLBs decode inline (skeleton + vasculature + heart).
//  2. The whole-body skeleton aligns to the shared HRA body space.
//  3. Raycasting posts Turkish/Latin names back to Flutter.
//  4. focusOnMesh() animates the camera onto a picked bone.
//  5. Layer opacity / visibility bridges work without errors.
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
  args: [
    '--no-sandbox',
    '--use-gl=angle',
    '--use-angle=swiftshader',
    '--enable-unsafe-swiftshader',
  ],
});
const page = await browser.newPage();
await page.setViewport({ width: 960, height: 720 });

const consoleErrors = [];
page.on('console', (m) => {
  if (m.type() === 'error') consoleErrors.push(m.text());
});
page.on('pageerror', (e) => consoleErrors.push('PAGEERROR: ' + e.message));

await page.goto('http://localhost:8080/assets/viewer/test_viewer.html', {
  waitUntil: 'domcontentloaded',
  timeout: 60000,
});

await page.waitForFunction(
  () =>
    (window.__log || []).filter((m) => m.includes('layerLoaded')).length >= 4,
  { timeout: 120000 },
);
console.log('All layers decoded and loaded OK');

const debug = JSON.parse(await page.evaluate(() => window.__debugInfo()));
console.log('DEBUG:', JSON.stringify(debug, null, 2));

const skel = debug.layers.skeletal;
const cardio = debug.layers.cardiovascular;
const failures = [];
if (!skel || skel.meshes < 150) failures.push('skeleton meshes missing');
if (!cardio || cardio.meshes < 50) failures.push('vascular meshes missing');
if (skel && skel.min) {
  const height = skel.max[1] - skel.min[1];
  if (Math.abs(height - 1.824) > 0.04) {
    failures.push(`skeleton body height ${height.toFixed(3)} != 1.824`);
  }
  if (Math.abs(skel.min[1] - -0.913) > 0.03) {
    failures.push(`skeleton feet not grounded on skin: minY=${skel.min[1]}`);
  }
}
if (cardio && cardio.max && cardio.max[1] > 1.0) {
  failures.push(`vascular layer outside body space: maxY=${cardio.max[1]}`);
}
const digestive = debug.layers.digestive;
if (!digestive || digestive.meshes < 5) {
  failures.push('Draco-compressed organ layer failed to decode');
}

const rect = await page.evaluate(() => {
  const c = document.querySelector('#container canvas');
  const r = c.getBoundingClientRect();
  return { x: r.x, y: r.y, w: r.width, h: r.height };
});

// Grid scan for pickable structures.
const picked = [];
for (let row = 0; row < 5; row++) {
  for (let col = 0; col < 5; col++) {
    const cx = 0.3 + col * 0.1;
    const cy = 0.15 + row * 0.15;
    await page.mouse.click(rect.x + rect.w * cx, rect.y + rect.h * cy);
    await new Promise((r) => setTimeout(r, 120));
    const last = await page.evaluate(
      () => (window.__log || []).slice(-1)[0] || '',
    );
    if (last.includes('"type":"part"')) {
      try {
        picked.push(JSON.parse(last));
      } catch (_) {}
    }
  }
}
const named = picked.filter((p) => p.names && p.names.tr);
console.log(`Picked ${picked.length} structures, ${named.length} with terms`);
console.log('Samples:', named.slice(0, 5).map((p) => p.meshName));
if (!named.length) failures.push('no structure with TR/LA names was picked');
if (!named.some((p) => p.names.la && !p.names.la.includes('Unknown'))) {
  failures.push('picked structures have no Latin term');
}

// Focus camera on a known bone.
const focusResult = await page.evaluate(() =>
  window.__focusOnMesh('left femur'),
);
await new Promise((r) => setTimeout(r, 900));
const afterFocus = JSON.parse(await page.evaluate(() => window.__debugInfo()));
console.log('focusOnMesh(left femur) ->', focusResult, 'target:', afterFocus.target);
if (!focusResult) failures.push('focusOnMesh did not find left femur');

const beforeOpacity = JSON.parse(
  await page.evaluate(() => window.__debugInfo()),
);
await page.evaluate(() => window.__setOpacity('skeletal', 0.35));
await page.evaluate(() => window.__toggleLayer('cardiovascular', false));
await new Promise((r) => setTimeout(r, 200));
const afterOpacity = JSON.parse(await page.evaluate(() => window.__debugInfo()));
if (afterOpacity.layers.skeletal.opacity !== 0.35) {
  failures.push('setOpacity bridge failed');
}
if (afterOpacity.layers.cardiovascular.visible !== false) {
  failures.push('toggleLayer bridge failed');
}
console.log(
  'Opacity check:',
  beforeOpacity.layers.skeletal.opacity,
  '->',
  afterOpacity.layers.skeletal.opacity,
);

await page.evaluate(() => window.__resetCamera());
await new Promise((r) => setTimeout(r, 800));
const afterReset = JSON.parse(await page.evaluate(() => window.__debugInfo()));
console.log('Reset camera:', afterReset.camera, 'target:', afterReset.target);

console.log('\nConsole errors:', consoleErrors.length ? consoleErrors : 'none');
if (consoleErrors.length) failures.push('console errors present');

await browser.close();

if (failures.length) {
  console.error('\nFAILURES:\n - ' + failures.join('\n - '));
  process.exit(1);
}
console.log('\nAll viewer checks passed.');
