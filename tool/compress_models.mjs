// Compresses every bundled .glb with EXT_meshopt_compression.
//
// The models stay single self-contained binary glTF files (no .bin side-car).
// three.js decodes meshopt natively once `assets/viewer/meshopt_decoder.js` is
// registered, which the viewer does at startup — no network access, no WASM
// fetch, and far smaller files than raw float32 geometry.
//
// Usage: node tool/compress_models.mjs [--dry]
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { readGlb } from './glb_utils.mjs';

const ROOT = path.resolve(import.meta.dirname, '..');
const MODELS = path.join(ROOT, 'assets/models');
const CLI = path.join(
  ROOT,
  'tool/node_modules/@gltf-transform/cli/bin/cli.js',
);
const dry = process.argv.includes('--dry');

function alreadyCompressed(file) {
  try {
    const { json } = readGlb(file);
    return (json.extensionsUsed || []).includes('EXT_meshopt_compression');
  } catch {
    return false;
  }
}

let before = 0;
let after = 0;
let count = 0;

for (const name of fs.readdirSync(MODELS).filter((f) => f.endsWith('.glb')).sort()) {
  const file = path.join(MODELS, name);
  const size = fs.statSync(file).size;
  before += size;
  if (alreadyCompressed(file)) {
    after += size;
    continue;
  }
  // gltf-transform picks the container from the output extension, so the temp
  // file must end in .glb or it writes JSON glTF with an external .bin.
  const tmp = path.join(MODELS, `.${name}.tmp.glb`);
  try {
    if (!dry) {
      execFileSync(process.execPath, [CLI, 'meshopt', file, tmp], {
        stdio: 'pipe',
      });
      const newSize = fs.statSync(tmp).size;
      if (newSize >= size) {
        fs.unlinkSync(tmp);
        after += size;
        console.log(`keep  ${name} (meshopt not smaller)`);
        continue;
      }
      try {
        fs.renameSync(tmp, file);
      } catch (renameErr) {
        // Windows can refuse to replace a file briefly held open (asset server,
        // indexer); copy over the contents instead and drop the temp file.
        fs.copyFileSync(tmp, file);
        fs.unlinkSync(tmp);
      }
      after += newSize;
      count++;
      console.log(
        `ok    ${name.padEnd(38)} ${(size / 1048576).toFixed(1).padStart(6)} -> ` +
          `${(newSize / 1048576).toFixed(1).padStart(6)} MB`,
      );
    }
  } catch (err) {
    if (fs.existsSync(tmp)) fs.unlinkSync(tmp);
    after += size;
    console.error(`ERR   ${name}: ${err.message.split('\n')[0]}`);
  }
}

console.log(
  `\n${count} files compressed. Total ${(before / 1048576).toFixed(0)} MB -> ` +
    `${(after / 1048576).toFixed(0)} MB.`,
);
