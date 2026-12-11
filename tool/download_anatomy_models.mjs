// Downloads every 3D model used by Human Almanac 3D into assets/models/.
//
// Sources (all open, medically derived — no stylised/low-poly assets):
//   • Human Reference Atlas (HuBMAP CCF) reference organs — CC BY 4.0
//     https://humanatlas.io
//   • BodyParts3D + Z-Anatomy derived skeleton / skeletal muscles — CC BY-SA
//     https://dbarchive.biosciencedbc.jp/en/bodyparts3d/
//   • BodyParts3D digestive organs missing from the HRA library (stomach,
//     oesophagus, gallbladder) — CC BY-SA 2.1 Japan
//
// Every output is a single self-contained binary .glb (no .bin side-car, no
// external URI), so the WebView can load it through the loopback asset server
// without CORS or missing-file errors.
//
// Usage:
//   node tool/download_anatomy_models.mjs            # everything
//   node tool/download_anatomy_models.mjs --skip-body # only HRA organs
import fs from 'node:fs';
import path from 'node:path';
import { pipeline } from 'node:stream/promises';
import { readGlb, isSelfContained, describeGlb } from './glb_utils.mjs';

const ROOT = path.resolve(import.meta.dirname, '..');
const OUT_DIR = path.join(ROOT, 'assets/models');
const CACHE_DIR = path.join(ROOT, 'tool/.cache');
const HRA_API = 'https://apps.humanatlas.io/api--staging/v1/reference-organs';

// Skeleton + skeletal muscles: one named mesh per structure, merged from
// BodyParts3D and Z-Anatomy into a single shared anatomical frame.
const BODY_SOURCES = [
  {
    url: 'https://raw.githubusercontent.com/JohanBellander/BodyExplorer/main/public/skeleton.glb',
    name: 'skeleton_male.glb',
    label: 'skeleton (BodyExplorer, BodyParts3D + Z-Anatomy)',
  },
  {
    url: 'https://raw.githubusercontent.com/JohanBellander/BodyExplorer/main/public/anatomy.glb',
    name: 'muscular_system_male.glb',
    label: 'skeletal muscles (BodyExplorer, BodyParts3D + Z-Anatomy)',
  },
];


/** Filenames for every HRA reference organ, keyed by `label|sex`. */
const HRA_NAMES = {
  'adipose|Female': 'adipose_female.glb',
  'adipose|Male': 'adipose_male.glb',
  'blood vasculature|Female': 'blood_vasculature_female.glb',
  'blood vasculature|Male': 'blood_vasculature_male.glb',
  'brain|Female': 'brain_female.glb',
  'brain|Male': 'brain_male.glb',
  'epiploic appendage of transverse colon|Female':
    'epiploic_appendage_female.glb',
  'epiploic appendage of transverse colon|Male':
    'epiploic_appendage_male.glb',
  'Left eye|Female': 'eye_left_female.glb',
  'Left eye|Male': 'eye_left_male.glb',
  'Right eye|Female': 'eye_right_female.glb',
  'Right eye|Male': 'eye_right_male.glb',
  'Left fallopian tube|Female': 'fallopian_tube_left_female.glb',
  'Right fallopian tube|Female': 'fallopian_tube_right_female.glb',
  'heart|Female': 'heart_female.glb',
  'heart|Male': 'heart_male.glb',
  'intervertebral disk|Female': 'intervertebral_disk_female.glb',
  'intervertebral disk|Male': 'intervertebral_disk_male.glb',
  'Left kidney|Female': 'kidney_left_female.glb',
  'Left kidney|Male': 'kidney_left_male.glb',
  'Right kidney|Female': 'kidney_right_female.glb',
  'Right kidney|Male': 'kidney_right_male.glb',
  'Left knee|Female': 'knee_left_female.glb',
  'Left knee|Male': 'knee_left_male.glb',
  'Right knee|Female': 'knee_right_female.glb',
  'Right knee|Male': 'knee_right_male.glb',
  'large intestine|Female': 'large_intestine_female.glb',
  'large intestine|Male': 'large_intestine_male.glb',
  'larynx|Female': 'larynx_female.glb',
  'larynx|Male': 'larynx_male.glb',
  'liver|Female': 'liver_female.glb',
  'liver|Male': 'liver_male.glb',
  'lung|Female': 'lung_female.glb',
  'lung|Male': 'lung_male.glb',
  'lymph node|Female': 'lymph_node_female.glb',
  'lymph node|Male': 'lymph_node_male.glb',
  'main bronchus|Female': 'main_bronchus_female.glb',
  'main bronchus|Male': 'main_bronchus_male.glb',
  'Left mammary gland|Female': 'mammary_gland_left_female.glb',
  'Right mammary gland|Female': 'mammary_gland_right_female.glb',
  'manubrium|Female': 'manubrium_female.glb',
  'mouth|Female': 'mouth_female.glb',
  'mouth|Male': 'mouth_male.glb',
  'omentum|Female': 'omentum_female.glb',
  'omentum|Male': 'omentum_male.glb',
  'Left ovary|Female': 'ovary_left_female.glb',
  'Right ovary|Female': 'ovary_right_female.glb',
  'Left palatine tonsil|Female': 'palatine_tonsil_left_female.glb',
  'Left palatine tonsil|Male': 'palatine_tonsil_left_male.glb',
  'Right palatine tonsil|Female': 'palatine_tonsil_right_female.glb',
  'Right palatine tonsil|Male': 'palatine_tonsil_right_male.glb',
  'pancreas|Female': 'pancreas_female.glb',
  'pancreas|Male': 'pancreas_male.glb',
  'pelvis|Female': 'pelvis_female.glb',
  'pelvis|Male': 'pelvis_male.glb',
  'placenta full term|Female': 'placenta_full_term_female.glb',
  'prostate|Male': 'prostate_male.glb',
  'Left renal pelvis|Female': 'renal_pelvis_left_female.glb',
  'Left renal pelvis|Male': 'renal_pelvis_left_male.glb',
  'Right renal pelvis|Female': 'renal_pelvis_right_female.glb',
  'Right renal pelvis|Male': 'renal_pelvis_right_male.glb',
  'skin|Female': 'skin_female.glb',
  'skin|Male': 'skin_male.glb',
  'small intestine|Female': 'small_intestine_female.glb',
  'small intestine|Male': 'small_intestine_male.glb',
  'spinal cord|Female': 'spinal_cord_female.glb',
  'spinal cord|Male': 'spinal_cord_male.glb',
  'spleen|Female': 'spleen_female.glb',
  'spleen|Male': 'spleen_male.glb',
  'sternum|Female': 'sternum_female.glb',
  'thymus|Female': 'thymus_female.glb',
  'thymus|Male': 'thymus_male.glb',
  'trachea|Female': 'trachea_female.glb',
  'trachea|Male': 'trachea_male.glb',
  'Left ureter|Female': 'ureter_left_female.glb',
  'Left ureter|Male': 'ureter_left_male.glb',
  'Right ureter|Female': 'ureter_right_female.glb',
  'Right ureter|Male': 'ureter_right_male.glb',
  'urinary bladder|Female': 'urinary_bladder_female.glb',
  'urinary bladder|Male': 'urinary_bladder_male.glb',
  'uterus|Female': 'uterus_female.glb',
};

const args = new Set(process.argv.slice(2));
const skipBody = args.has('--skip-body');
const only = [...args].find((a) => a.startsWith('--only='))?.slice(7);

const stats = { downloaded: 0, skipped: 0, failed: 0, bytes: 0 };
const problems = [];

function looksLikeGlb(file) {
  if (!fs.existsSync(file) || fs.statSync(file).size < 20) return false;
  const fd = fs.openSync(file, 'r');
  const magic = Buffer.alloc(4);
  fs.readSync(fd, magic, 0, 4, 0);
  fs.closeSync(fd);
  return magic.toString('utf8') === 'glTF';
}

async function save(url, dest) {
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  const res = await fetch(url, { redirect: 'follow' });
  if (!res.ok || !res.body) throw new Error(`HTTP ${res.status} for ${url}`);
  await pipeline(res.body, fs.createWriteStream(dest));
}

async function ensure(url, fileName, { label = '' } = {}) {
  const dest = path.join(OUT_DIR, fileName);
  if (only && !fileName.includes(only)) return;
  if (looksLikeGlb(dest)) {
    const { json } = readGlb(dest);
    if (isSelfContained(json)) {
      stats.skipped++;
      console.log(`SKIP ${fileName} (already self-contained)`);
      return;
    }
    console.warn(`Redownloading ${fileName}: external buffer URI detected`);
  }
  try {
    const tmp = `${dest}.part`;
    await save(url, tmp);
    const { json } = readGlb(tmp);
    if (!isSelfContained(json)) {
      throw new Error('not self-contained (references an external .bin)');
    }
    fs.renameSync(tmp, dest);
    const { bytes } = readGlb(dest);
    stats.downloaded++;
    stats.bytes += bytes;
    console.log(`OK   ${fileName} (${(bytes / 1048576).toFixed(1)} MB)` +
      (label ? ` — ${label}` : ''));
  } catch (err) {
    stats.failed++;
    problems.push(`${fileName}: ${err.message}`);
    console.error(`ERR  ${fileName}: ${err.message}`);
  }
}

// ───────────────────────────── HRA REFERENCE ORGANS ────────────────────────
async function downloadHra() {
  const res = await fetch(HRA_API);
  if (!res.ok) throw new Error(`HRA API failed: ${res.status}`);
  const organs = await res.json();
  console.log(`HRA reference organs: ${organs.length} entries`);

  const seen = new Map();
  for (const organ of organs) {
    const file = organ.object?.file;
    const key = `${organ.label}|${organ.sex}`;
    const name = HRA_NAMES[key];
    if (!file) continue;
    if (!name) {
      console.warn(`No local filename mapped for "${key}"`);
      continue;
    }
    if (seen.has(name)) {
      if (seen.get(name) !== file) {
        throw new Error(`Two HRA URLs map to ${name}`);
      }
      continue;
    }
    seen.set(name, file);
    await ensure(file, name, { label: `HRA ${organ.label} (${organ.sex})` });
  }
  console.log(`HRA mapped files: ${seen.size}`);
}

// ─────────────────── SKELETON + MUSCLES (BODYEXPLORER) ─────────────────────
async function downloadBody() {
  for (const src of BODY_SOURCES) {
    await ensure(src.url, src.name, { label: src.label });
    // Female variants use the same reference figure until a female dataset is
    // published; the UI needs both paths to exist for a seamless switch.
    const female = src.name.replace('_male.glb', '_female.glb');
    const maleDest = path.join(OUT_DIR, src.name);
    const femaleDest = path.join(OUT_DIR, female);
    if (!only && looksLikeGlb(maleDest) && !looksLikeGlb(femaleDest)) {
      fs.copyFileSync(maleDest, femaleDest);
      console.log(`COPY ${female} (sex variant of ${src.name})`);
    }
  }
}

async function main() {
  fs.mkdirSync(OUT_DIR, { recursive: true });
  await downloadHra();
  if (!skipBody) {
    await downloadBody();
    // Stomach, oesophagus, gallbladder and the peripheral nerve tree are not in
    // the HRA reference-organ library; they are converted from BodyParts3D 4.3.
    console.log('\nBuilding BodyParts3D organs and peripheral nerves…');
    const { execFileSync } = await import('node:child_process');
    execFileSync(
      process.execPath,
      [path.join(ROOT, 'tool/build_bodyparts3d_models.mjs')],
      { stdio: 'inherit' },
    );
  }
  console.log('\nModel inventory:');
  for (const file of fs.readdirSync(OUT_DIR).filter((f) => f.endsWith('.glb')).sort()) {
    try {
      const d = describeGlb(path.join(OUT_DIR, file));
      console.log(
        `  ${file.padEnd(42)} ${String(d.meshes).padStart(4)} meshes  ` +
          `${d.mb.toFixed(1).padStart(6)} MB  ${d.selfContained ? 'embedded' : 'EXTERNAL!'}`,
      );
    } catch (err) {
      console.log(`  ${file} — unreadable: ${err.message}`);
    }
  }
  console.log(
    `\nDone: ${stats.downloaded} downloaded, ${stats.skipped} skipped, ` +
      `${stats.failed} failed, ${(stats.bytes / 1048576).toFixed(0)} MB fetched.`,
  );
  if (problems.length) {
    console.log('\nProblems:');
    problems.forEach((p) => console.log(' -', p));
    process.exitCode = 1;
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
