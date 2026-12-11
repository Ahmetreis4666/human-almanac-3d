// Scans every bundled .glb and reports the anatomical structures inside it.
//
// Output:
//   tool/.cache/mesh_names.json   { file: [mesh names] }
//   tool/.cache/mesh_report.txt   human-readable inventory
//
// Usage: node tool/extract_mesh_names.mjs
import fs from 'node:fs';
import path from 'node:path';
import { readGlb, meshNames, worldBounds } from './glb_utils.mjs';

const ROOT = path.resolve(import.meta.dirname, '..');
const MODELS = path.join(ROOT, 'assets/models');
const CACHE = path.join(ROOT, 'tool/.cache');

const files = fs.readdirSync(MODELS).filter((f) => f.endsWith('.glb')).sort();
const inventory = {};
const lines = [];
let total = 0;

for (const file of files) {
  const { json } = readGlb(path.join(MODELS, file));
  const names = meshNames(json);
  const bounds = worldBounds(json);
  inventory[file] = names;
  total += names.length;
  lines.push(
    `${file}\t${names.length} meshes\t` +
      (bounds
        ? `bounds ${bounds.min.map((v) => v.toFixed(2))} .. ${bounds.max
            .map((v) => v.toFixed(2))}`
        : 'no bounds'),
  );
  for (const n of names) lines.push(`  ${n}`);
}

fs.mkdirSync(CACHE, { recursive: true });
fs.writeFileSync(
  path.join(CACHE, 'mesh_names.json'),
  JSON.stringify(inventory, null, 2),
);
fs.writeFileSync(path.join(CACHE, 'mesh_report.txt'), lines.join('\n'));

console.log(`${files.length} models, ${total} named meshes.`);
console.log(`Wrote tool/.cache/mesh_names.json and mesh_report.txt`);

// Quick summary per logical system.
const groups = {
  skeletal: ['skeleton_male.glb', 'skeleton_female.glb'],
  muscular: ['muscular_system_male.glb'],
  cardiovascular: ['heart_male.glb', 'blood_vasculature_male.glb'],
  nervous: ['brain_male.glb', 'spinal_cord_male.glb', 'nervous_system_male.glb'],
  respiratory: ['lung_male.glb', 'trachea_male.glb', 'larynx_male.glb', 'main_bronchus_male.glb'],
  digestive: [
    'mouth_male.glb', 'esophagus_male.glb', 'stomach_male.glb',
    'liver_male.glb', 'gallbladder_male.glb', 'pancreas_male.glb',
    'small_intestine_male.glb', 'large_intestine_male.glb',
    'omentum_male.glb', 'epiploic_appendage_male.glb',
  ],
  urogenital: ['kidney_left_male.glb', 'ureter_left_male.glb', 'urinary_bladder_male.glb'],
  lymphatic: ['spleen_male.glb', 'thymus_male.glb', 'lymph_node_male.glb'],
  integumentary: ['skin_male.glb'],
};
for (const [system, list] of Object.entries(groups)) {
  const count = list.reduce((n, f) => n + (inventory[f]?.length || 0), 0);
  console.log(`  ${system.padEnd(15)} ${String(count).padStart(4)} meshes`);
}
