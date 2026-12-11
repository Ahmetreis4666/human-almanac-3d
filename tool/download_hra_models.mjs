// Downloads all Human Reference Atlas (HRA) 3D Reference Organ GLB files
// (CC BY 4.0, https://humanatlas.io) into assets/models/ with readable names.
//
// Usage: node tool/download_hra_models.mjs
import fs from 'node:fs';
import path from 'node:path';
import { pipeline } from 'node:stream/promises';

const API = 'https://apps.humanatlas.io/api--staging/v1/reference-organs';
const OUT_DIR = 'assets/models';

// Human-friendly label overrides for long or awkward API labels.
const LABEL_OVERRIDES = {
  'epiploic appendage of transverse colon': 'epiploic_appendage',
};

function toFileName(label, sex) {
  const key = label.toLowerCase().trim();
  let core = LABEL_OVERRIDES[key] ?? key;
  // Move left/right to the end: "Left kidney" -> "kidney_left".
  let side = '';
  const sideMatch = core.match(/^(left|right)\s+(.+)$/);
  if (sideMatch) {
    side = '_' + sideMatch[1];
    core = sideMatch[2];
  }
  const slug = core.replace(/[^a-z0-9]+/g, '_').replace(/^_+|_+$/g, '');
  return `${slug}${side}_${sex.toLowerCase()}.glb`;
}

const response = await fetch(API);
if (!response.ok) throw new Error(`HRA API failed: ${response.status}`);
const organs = await response.json();

// One file per unique GLB URL.
const seen = new Map();
for (const organ of organs) {
  const file = organ.object?.file;
  if (!file) continue;
  if (!seen.has(file)) seen.set(file, { label: organ.label, sex: organ.sex });
}

const entries = [...seen.entries()].map(([url, { label, sex }]) => ({
  url,
  label,
  sex,
  name: toFileName(label, sex),
}));

// Collision check.
const byName = new Map();
for (const e of entries) {
  if (byName.has(e.name)) {
    console.error(`COLLISION: ${e.name} <- ${byName.get(e.name).url} and ${e.url}`);
    process.exit(1);
  }
  byName.set(e.name, e);
}

console.log(`Total unique models: ${entries.length}`);
fs.mkdirSync(OUT_DIR, { recursive: true });

let downloaded = 0;
let skipped = 0;
let failed = 0;
let totalBytes = 0;

for (const e of entries) {
  const dest = path.join(OUT_DIR, e.name);
  if (fs.existsSync(dest) && fs.statSync(dest).size > 0) {
    // Re-verify existing files so re-runs catch partial/corrupt downloads.
    const existing = fs.readFileSync(dest);
    if (existing.toString('utf8', 0, 4) === 'glTF') {
      skipped++;
      continue;
    }
    console.warn(`Re-downloading corrupt file: ${e.name}`);
  }
  try {
    const res = await fetch(e.url);
    if (!res.ok || !res.body) throw new Error(`HTTP ${res.status}`);
    await pipeline(res.body, fs.createWriteStream(dest));
    const buf = fs.readFileSync(dest);
    const magic = buf.toString('utf8', 0, 4);
    if (magic !== 'glTF') throw new Error(`Bad GLB magic: ${magic}`);
    totalBytes += buf.length;
    downloaded++;
    console.log(`OK  ${e.name} (${(buf.length / 1048576).toFixed(1)} MB)`);
  } catch (err) {
    failed++;
    console.error(`ERR ${e.name}: ${err.message}`);
  }
}

console.log(
  `\nDone: ${downloaded} downloaded, ${skipped} skipped, ${failed} failed, ` +
    `${(totalBytes / 1048576).toFixed(0)} MB downloaded this run.`,
);
