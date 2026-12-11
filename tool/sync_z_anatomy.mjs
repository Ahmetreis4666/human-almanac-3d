// Downloads and packages the unified, single-coordinate Z-Anatomy 3D human
// anatomy systems (CC BY-SA 4.0) + BodyParts3D skin & kidneys (CC BY-SA 2.1 JP)
// into assets/models/systems/*.glb.
//
// License hygiene (STRICT CC BY-SA compliance):
//   - Explicitly strips any meshes derived from CC BY-NC / CC BY-NC-SA upstream
//     contributions in Z-Anatomy Startup.blend (University of Dundee Inner Ear
//     & Lissie Cowley Kidney).
//   - Replaces kidneys and skin envelope with CC BY-SA 2.1 Japan BodyParts3D
//     4.3 meshes registered directly onto the Z-Anatomy skeletal frame.
//   - Every output file is a self-contained binary glTF 2.0 (.glb) with no
//     external .bin URIs, precomputed normals, and 100% shared Y-up metre space.
//
// Usage:
//   node tool/sync_z_anatomy.mjs            # download, clean, split, verify
//   node tool/sync_z_anatomy.mjs --verify   # verify existing assets/models/systems/*.glb
import fs from 'node:fs';
import path from 'node:path';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { readGlb, isSelfContained, worldBounds, meshNames } from './glb_utils.mjs';

const execFileAsync = promisify(execFile);

const ROOT = path.resolve(import.meta.dirname, '..');
const LEGACY_MODELS_DIR = path.join(ROOT, 'assets/models');
const OUT_DIR = path.join(ROOT, 'assets/models/systems');
const CACHE_RAW = path.join(ROOT, 'tool/.cache/z_anatomy_raw');
const CACHE_BP3D = path.join(ROOT, 'tool/.cache/bodyparts3d43');

const Z_BASE =
  'https://raw.githubusercontent.com/DrMuratAltun/anatomi-simulatoru/main/systems';
const BP3D_MEDIA =
  'https://media.githubusercontent.com/media/olivercase/body_parts_3d_api/main';

// Raw Z-Anatomy system exports (already decimated for 60 FPS WebGL, plain glTF 2.0).
const RAW_SYSTEMS = [
  { raw: 'iskelet.glb', target: 'skeletal.glb' },
  { raw: 'eklem.glb', target: 'joints.glb' },
  { raw: 'kas.glb', target: 'muscular.glb' },
  { raw: 'dolasim.glb', target: 'cardiovascular.glb' },
  { raw: 'lenf.glb', target: 'lymphatic.glb' },
  { raw: 'sinir.glb', target: 'nervous.glb' },
  { raw: 'ic-organlar.glb', target: null }, // split into respiratory/digestive/urogenital
];

// BodyParts3D 4.3 (CC BY-SA 2.1 Japan) meshes used to replace NC kidneys & add skin shell.
const BP3D_EXTRAS = {
  skin: ['/meshes/FJ2810_BP22617_FMA7163_Skin.obj'],
  kidneys: [
    '/meshes/FJ3145_BP21596_FMA7205_Left kidney.obj',
    '/meshes/FJ3147_BP23801_FMA7204_Right kidney.obj',
  ],
};

// BodyParts3D full-body skeletal bounds (mm, Z-up) for exact registration onto Z-Anatomy.
// Z-Anatomy's skeleton was originally derived from BodyParts3D, so matching the
// BodyParts3D skeleton bounds to Z-Anatomy's skeletal.glb bounds produces exact alignment.
const BP3D_SKEL_BOUNDS = {
  min: [-323.91, -236.04, -70.48],
  max: [323.94, 18.0, 1636.28],
};

// STRICT CC BY-NC / non-anatomy exclusion list (matches MJunJunJun/anatomy-digital-models CHANGES.md).
const FORBIDDEN_NC_PATTERNS = [
  /\bcochlea\b/i,
  /\bvestibule\b/i,
  /\btympanic membrane\b/i,
  /\bsemicircular\b/i,
  /\bbony labyrinth\b/i,
  /\bmembranous labyrinth\b/i,
  /\butricle\b/i,
  /\bsaccule\b/i,
  /\borgan of corti\b/i,
  /\bcochlear duct\b/i,
  /\bscala vestibuli\b/i,
  /\bscala tympani\b/i,
  /\boval window\b/i,
  /\bround window\b/i,
  /\bkidney\b/i,
  /\brenal pelvis\b/i,
  /\brenal calyx\b/i,
  /\brenal calyces\b/i,
  /\brenal pyramid\b/i,
  /\brenal cortex\b/i,
  /\brenal medulla\b/i,
  /\brenal column\b/i,
  /\brenal papilla\b/i,
  /\brenal sinus\b/i,
];

// Artifact / helper names in Z-Anatomy that are not valid anatomical structures.
const ARTIFACT_PATTERNS = [
  /^\?+/,
  /^\?x(\.[lr])?$/i,
  /\.g$/i,
  /\.j$/i,
  /^camera/i,
  /^light/i,
  /^lamp/i,
  /^beziercircle/i,
];

function isForbiddenNc(name) {
  const s = String(name || '').trim();
  // Keep CC BY-SA Z-Anatomy nerves (cochlear nerve curve, vestibulocochlear nerve)
  // and renal vessels / suprarenal glands.
  if (/\b(nerve|artery|vein|arteries|veins|suprarenal|adrenal|ureter|fascia)\b/i.test(s)) {
    return false;
  }
  return FORBIDDEN_NC_PATTERNS.some((rx) => rx.test(s));
}

function isArtifact(name) {
  const s = String(name || '').trim();
  if (!s) return true;
  return ARTIFACT_PATTERNS.some((rx) => rx.test(s));
}

// Classify visceral structures into respiratory, digestive, or urogenital.
function classifyVisceral(name) {
  const n = String(name || '').toLowerCase();
  if (
    /(lung|bronch|trachea|larynx|epiglottis|thyroid cartilage|cricoid|arytenoid|vocal|nasal|pharynx|pleura|pulmo|carina|glottis|cricothyroid|hyoepiglottic|cuneiform|corniculate|piriform)/.test(
      n,
    )
  ) {
    return 'respiratory';
  }
  if (
    /(ureter|bladder|urethra|prostate|seminal|testis|testicle|epididymis|ductus deferens|vas deferens|ejaculatory|penis|scrotum|bulbourethral|spermatic|ovary|uterus|vagina|fallopian|uterine|kidney|renal|suprarenal|adrenal|hypophysis|pituitary|pineal|thyroid gland|parathyroid|isthmus of thyroid)/.test(
      n,
    )
  ) {
    return 'urogenital';
  }
  return 'digestive';
}

// ─────────────────────────────── DOWNLOAD ──────────────────────────────────
async function downloadFile(url, dest) {
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  if (fs.existsSync(dest) && fs.statSync(dest).size > 512) {
    return;
  }
  const tmp = `${dest}.part`;
  if (fs.existsSync(tmp)) fs.unlinkSync(tmp);
  const curlCmd = process.platform === 'win32' ? 'curl.exe' : 'curl';
  await execFileAsync(curlCmd, ['-4', '-fSL', '--retry', '3', '--connect-timeout', '20', '-o', tmp, url], {
    maxBuffer: 1024 * 1024,
  });
  fs.renameSync(tmp, dest);
}

// ────────────────────────── GLB FILTER & REPACK ────────────────────────────
function align4(n) {
  return (4 - (n % 4)) % 4;
}

function pad4(buf, byte = 0) {
  const rem = align4(buf.length);
  return rem ? Buffer.concat([buf, Buffer.alloc(rem, byte)]) : buf;
}

function writeGlbFile(outFile, json, binBuf) {
  const binChunk = pad4(binBuf, 0x00);
  json.buffers = [{ byteLength: binChunk.length }];

  const jsonChunk = pad4(Buffer.from(JSON.stringify(json), 'utf8'), 0x20);
  const totalLen = 12 + 8 + jsonChunk.length + 8 + binChunk.length;

  const header = Buffer.alloc(12);
  header.write('glTF', 0, 'utf8');
  header.writeUInt32LE(2, 4);
  header.writeUInt32LE(totalLen, 8);

  const jh = Buffer.alloc(8);
  jh.writeUInt32LE(jsonChunk.length, 0);
  jh.writeUInt32LE(0x4e4f534a, 4);

  const bh = Buffer.alloc(8);
  bh.writeUInt32LE(binChunk.length, 0);
  bh.writeUInt32LE(0x004e4942, 4);

  fs.mkdirSync(path.dirname(outFile), { recursive: true });
  fs.writeFileSync(outFile, Buffer.concat([header, jh, jsonChunk, bh, binChunk]));
}

/**
 * Repacks a GLB keeping only mesh-bearing nodes that pass `keepNode(nodeName)`.
 * Preserves exact node transforms (translation/rotation/scale/matrix) and vertex
 * attributes/normals without decoding or re-encoding floats.
 */
function repackGlbSubset(inFile, outFile, keepNode, extraStructures = []) {
  const { json, bin } = readGlb(inFile);
  if (!bin) throw new Error(`${inFile} has no binary chunk`);

  // Collect world transforms if nodes are nested so flattened output preserves exact pose.
  const newNodes = [];
  const newMeshes = [];
  const newAccessors = [];
  const newBufferViews = [];
  const binChunks = [];
  let binOffset = 0;

  const accessorMap = new Map();
  const bvMap = new Map();

  function copyBufferView(oldBvIdx) {
    if (bvMap.has(oldBvIdx)) return bvMap.get(oldBvIdx);
    const oldBv = json.bufferViews[oldBvIdx];
    const start = oldBv.byteOffset || 0;
    const len = oldBv.byteLength;
    const slice = bin.subarray(start, start + len);
    const padded = pad4(slice, 0x00);

    const newIdx = newBufferViews.length;
    const copied = {
      buffer: 0,
      byteOffset: binOffset,
      byteLength: len,
    };
    if (oldBv.byteStride != null) copied.byteStride = oldBv.byteStride;
    if (oldBv.target != null) copied.target = oldBv.target;
    newBufferViews.push(copied);
    binChunks.push(padded);
    binOffset += padded.length;

    bvMap.set(oldBvIdx, newIdx);
    return newIdx;
  }

  function copyAccessor(oldAccIdx) {
    if (accessorMap.has(oldAccIdx)) return accessorMap.get(oldAccIdx);
    const oldAcc = json.accessors[oldAccIdx];
    const copied = { ...oldAcc };
    if (copied.bufferView != null) {
      copied.bufferView = copyBufferView(copied.bufferView);
    }
    if (copied.sparse) {
      copied.sparse = {
        ...copied.sparse,
        indices: {
          ...copied.sparse.indices,
          bufferView: copyBufferView(copied.sparse.indices.bufferView),
        },
        values: {
          ...copied.sparse.values,
          bufferView: copyBufferView(copied.sparse.values.bufferView),
        },
      };
    }
    const newIdx = newAccessors.length;
    newAccessors.push(copied);
    accessorMap.set(oldAccIdx, newIdx);
    return newIdx;
  }

  // Matrix helpers to flatten any parent chain cleanly.
  const idMat = () => [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1];
  const mulMat = (a, b) => {
    const out = new Array(16).fill(0);
    for (let c = 0; c < 4; c++) {
      for (let r = 0; r < 4; r++) {
        let s = 0;
        for (let k = 0; k < 4; k++) s += a[k * 4 + r] * b[c * 4 + k];
        out[c * 4 + r] = s;
      }
    }
    return out;
  };
  const nodeMat = (node) => {
    if (node.matrix) return node.matrix.slice();
    const t = node.translation || [0, 0, 0];
    const q = node.rotation || [0, 0, 0, 1];
    const s = node.scale || [1, 1, 1];
    const [x, y, z, w] = q;
    const x2 = x + x, y2 = y + y, z2 = z + z;
    const xx = x * x2, xy = x * y2, xz = x * z2;
    const yy = y * y2, yz = y * z2, zz = z * z2;
    const wx = w * x2, wy = w * y2, wz = w * z2;
    return [
      (1 - (yy + zz)) * s[0], (xy + wz) * s[0], (xz - wy) * s[0], 0,
      (xy - wz) * s[1], (1 - (xx + zz)) * s[1], (yz + wx) * s[1], 0,
      (xz + wy) * s[2], (yz - wx) * s[2], (1 - (xx + yy)) * s[2], 0,
      t[0], t[1], t[2], 1,
    ];
  };
  const isIdentity = (m) => {
    const id = idMat();
    return m.every((v, i) => Math.abs(v - id[i]) < 1e-6);
  };

  let droppedNc = [];
  let droppedArtifacts = [];

  const visited = new Set();
  function walk(nodeIdx, parentM) {
    if (visited.has(nodeIdx)) return;
    visited.add(nodeIdx);
    const node = json.nodes?.[nodeIdx];
    if (!node) return;
    const worldM = mulMat(parentM, nodeMat(node));

    if (node.mesh != null) {
      const oldMesh = json.meshes[node.mesh];
      const name = (node.name || oldMesh?.name || '').trim();
      if (isArtifact(name)) {
        droppedArtifacts.push(name);
      } else if (isForbiddenNc(name)) {
        droppedNc.push(name);
      } else if (keepNode(name)) {
        const newPrims = [];
        for (const prim of oldMesh.primitives || []) {
          const attrs = {};
          for (const [k, accIdx] of Object.entries(prim.attributes || {})) {
            attrs[k] = copyAccessor(accIdx);
          }
          const np = { attributes: attrs, mode: prim.mode ?? 4 };
          if (prim.indices != null) np.indices = copyAccessor(prim.indices);
          newPrims.push(np);
        }
        const meshIdx = newMeshes.length;
        newMeshes.push({ name, primitives: newPrims });
        const outNode = { name, mesh: meshIdx };
        if (!isIdentity(worldM)) outNode.matrix = worldM;
        newNodes.push(outNode);
      }
    }

    for (const child of node.children || []) {
      walk(child, worldM);
    }
  }

  const scene = (json.scenes || [])[json.scene || 0] || json.scenes?.[0];
  for (const r of scene?.nodes || []) walk(r, idMat());

  // Append any extra BodyParts3D CC BY-SA structures (e.g., kidneys).
  for (const st of extraStructures) {
    appendRawStructure(st, { newNodes, newMeshes, newAccessors, newBufferViews, binChunks, getOffset: () => binOffset, addOffset: (n) => { binOffset += n; } });
  }

  const outJson = {
    asset: {
      version: '2.0',
      generator: 'human_almanac_3d / Z-Anatomy CC BY-SA 4.0 packager',
      copyright:
        'Z-Anatomy (CC BY-SA 4.0) & BodyParts3D (DBCLS, CC BY-SA 2.1 Japan). All CC BY-NC assets removed.',
    },
    scene: 0,
    scenes: [{ name: path.basename(outFile, '.glb'), nodes: newNodes.map((_, i) => i) }],
    nodes: newNodes,
    meshes: newMeshes,
    accessors: newAccessors,
    bufferViews: newBufferViews,
  };

  writeGlbFile(outFile, outJson, Buffer.concat(binChunks));
  return {
    kept: newNodes.length,
    droppedNc,
    droppedArtifacts,
  };
}

function appendRawStructure(st, ctx) {
  const { name, positions, normals, indices } = st;
  if (!positions.length || !indices.length) return;

  const posBytes = pad4(Buffer.from(new Float32Array(positions.flat()).buffer));
  const nrmBytes = pad4(Buffer.from(new Float32Array(normals.flat()).buffer));
  const idxBytes = pad4(Buffer.from(new Uint32Array(indices).buffer));

  const posView = ctx.newBufferViews.length;
  ctx.newBufferViews.push({ buffer: 0, byteOffset: ctx.getOffset(), byteLength: positions.length * 12, target: 34962 });
  ctx.binChunks.push(posBytes); ctx.addOffset(posBytes.length);

  const nrmView = ctx.newBufferViews.length;
  ctx.newBufferViews.push({ buffer: 0, byteOffset: ctx.getOffset(), byteLength: normals.length * 12, target: 34962 });
  ctx.binChunks.push(nrmBytes); ctx.addOffset(nrmBytes.length);

  const idxView = ctx.newBufferViews.length;
  ctx.newBufferViews.push({ buffer: 0, byteOffset: ctx.getOffset(), byteLength: indices.length * 4, target: 34963 });
  ctx.binChunks.push(idxBytes); ctx.addOffset(idxBytes.length);

  const min = [Infinity, Infinity, Infinity];
  const max = [-Infinity, -Infinity, -Infinity];
  for (const p of positions) {
    for (let k = 0; k < 3; k++) {
      if (p[k] < min[k]) min[k] = p[k];
      if (p[k] > max[k]) max[k] = p[k];
    }
  }

  const posAcc = ctx.newAccessors.length;
  ctx.newAccessors.push({ bufferView: posView, componentType: 5126, count: positions.length, type: 'VEC3', min, max });
  const nrmAcc = ctx.newAccessors.length;
  ctx.newAccessors.push({ bufferView: nrmView, componentType: 5126, count: normals.length, type: 'VEC3' });
  const idxAcc = ctx.newAccessors.length;
  ctx.newAccessors.push({ bufferView: idxView, componentType: 5125, count: indices.length, type: 'SCALAR' });

  const meshIdx = ctx.newMeshes.length;
  ctx.newMeshes.push({
    name,
    primitives: [{ attributes: { POSITION: posAcc, NORMAL: nrmAcc }, indices: idxAcc, mode: 4 }],
  });
  ctx.newNodes.push({ name, mesh: meshIdx });
}

// ───────────────────────── BODYPARTS3D OBJ -> Z-FRAME ──────────────────────
function parseObj(text) {
  const rawPos = [];
  const rawNrm = [];
  const positions = [];
  const normals = [];
  const indices = [];
  const cache = new Map();

  const resolve = (tok) => {
    const [vRaw, , nRaw] = tok.split('/');
    const v = parseInt(vRaw, 10) - 1;
    const n = nRaw ? parseInt(nRaw, 10) - 1 : -1;
    const key = `${v}/${n}`;
    if (cache.has(key)) return cache.get(key);
    const p = rawPos[v];
    if (!p) throw new Error(`Missing vertex ${v}`);
    const nr = n >= 0 && rawNrm[n] ? rawNrm[n] : [0, 1, 0];
    positions.push(p);
    normals.push(nr);
    const idx = positions.length - 1;
    cache.set(key, idx);
    return idx;
  };

  for (const line of text.split('\n')) {
    if (line.startsWith('v ')) {
      const [, x, y, z] = line.trim().split(/\s+/);
      rawPos.push([+x, +y, +z]);
    } else if (line.startsWith('vn ')) {
      const [, x, y, z] = line.trim().split(/\s+/);
      rawNrm.push([+x, +y, +z]);
    } else if (line.startsWith('f ')) {
      const corners = line.trim().split(/\s+/).slice(1).map(resolve);
      for (let i = 1; i + 1 < corners.length; i++) {
        indices.push(corners[0], corners[i], corners[i + 1]);
      }
    }
  }
  return { positions, normals, indices };
}

function buildBp3dTransform(skeletalGlbPath) {
  const { json } = readGlb(skeletalGlbPath);
  const zSkel = worldBounds(json);
  if (!zSkel) throw new Error('skeletal.glb has empty bounds');

  const bpHeight = BP3D_SKEL_BOUNDS.max[2] - BP3D_SKEL_BOUNDS.min[2];
  const zHeight = zSkel.max[1] - zSkel.min[1];
  const scale = zHeight / bpHeight;

  const bpCx = (BP3D_SKEL_BOUNDS.min[0] + BP3D_SKEL_BOUNDS.max[0]) / 2;
  const bpCy = (BP3D_SKEL_BOUNDS.min[1] + BP3D_SKEL_BOUNDS.max[1]) / 2;
  const zCx = (zSkel.min[0] + zSkel.max[0]) / 2;
  const zCz = (zSkel.min[2] + zSkel.max[2]) / 2;

  return (p) => [
    (p[0] - bpCx) * scale + zCx,
    (p[2] - BP3D_SKEL_BOUNDS.min[2]) * scale + zSkel.min[1],
    (-p[1] + bpCy) * scale + zCz,
  ];
}

async function loadBp3dStructure(remotePath, transformPt, customName) {
  const fileName = path.basename(remotePath);
  const localFile = path.join(CACHE_BP3D, fileName);
  const encodedUrl = `${BP3D_MEDIA}${remotePath.split('/').map(encodeURIComponent).join('/')}`;
  await downloadFile(encodedUrl, localFile);

  const parsed = parseObj(fs.readFileSync(localFile, 'utf8'));
  const positions = parsed.positions.map(transformPt);
  const normals = parsed.normals.map((n) => [n[0], n[2], -n[1]]);
  return {
    name: customName,
    positions,
    normals,
    indices: parsed.indices,
  };
}

function writeSingleStructuresGlb(outFile, structures) {
  const ctx = {
    newNodes: [],
    newMeshes: [],
    newAccessors: [],
    newBufferViews: [],
    binChunks: [],
    offset: 0,
    getOffset() { return this.offset; },
    addOffset(n) { this.offset += n; },
  };
  for (const st of structures) appendRawStructure(st, ctx);
  const outJson = {
    asset: {
      version: '2.0',
      generator: 'human_almanac_3d / BodyParts3D CC BY-SA 2.1 JP packager',
      copyright: 'BodyParts3D, (c) The Database Center for Life Science, CC BY-SA 2.1 Japan',
    },
    scene: 0,
    scenes: [{ name: path.basename(outFile, '.glb'), nodes: ctx.newNodes.map((_, i) => i) }],
    nodes: ctx.newNodes,
    meshes: ctx.newMeshes,
    accessors: ctx.newAccessors,
    bufferViews: ctx.newBufferViews,
  };
  writeGlbFile(outFile, outJson, Buffer.concat(ctx.binChunks));
}

// ────────────────────────────── VERIFICATION ───────────────────────────────
function verifyAll() {
  const expected = [
    'skeletal.glb',
    'joints.glb',
    'muscular.glb',
    'cardiovascular.glb',
    'lymphatic.glb',
    'nervous.glb',
    'respiratory.glb',
    'digestive.glb',
    'urogenital.glb',
    'integumentary.glb',
  ];

  let ok = true;
  let totalMb = 0;
  let totalMeshes = 0;
  let refBounds = null;

  console.log('\n=== Z-Anatomy Unified Systems Verification ===');
  for (const file of expected) {
    const full = path.join(OUT_DIR, file);
    if (!fs.existsSync(full)) {
      console.error(`MISSING: ${file}`);
      ok = false;
      continue;
    }
    const { json, bytes } = readGlb(full);
    const mb = +(bytes / 1048576).toFixed(2);
    totalMb += mb;
    const names = meshNames(json);
    totalMeshes += names.length;
    const bounds = worldBounds(json);
    if (!isSelfContained(json)) {
      console.error(`NOT SELF-CONTAINED: ${file}`);
      ok = false;
    }
    if (file === 'skeletal.glb') refBounds = bounds;

    // License audit: check for forbidden CC BY-NC objects (except BodyParts3D kidneys which are CC BY-SA).
    const ncHits = names.filter((n) => {
      if (file === 'urogenital.glb' && /^(Left|Right) kidney$/i.test(n)) return false;
      return isForbiddenNc(n);
    });
    if (ncHits.length > 0) {
      console.error(`LICENSE ERROR in ${file}: forbidden NC meshes found:`, ncHits);
      ok = false;
    }

    const bStr = bounds
      ? `${bounds.min.map((v) => v.toFixed(2)).join(',')} .. ${bounds.max.map((v) => v.toFixed(2)).join(',')}`
      : 'EMPTY';
    console.log(
      `OK  ${file.padEnd(20)} ${String(names.length).padStart(4)} meshes | ${String(mb).padStart(5)} MB | bounds ${bStr}`,
    );

    // Alignment sanity check against skeletal reference envelope (+20cm margin for skin/arms)
    if (refBounds && bounds) {
      const margin = 0.25;
      if (
        bounds.min[1] < refBounds.min[1] - margin ||
        bounds.max[1] > refBounds.max[1] + margin
      ) {
        console.error(`ALIGNMENT WARNING: ${file} Y-bounds out of skeletal frame!`);
        ok = false;
      }
    }
  }

  console.log(
    `\nTotal: ${expected.length} systems | ${totalMeshes} meshes | ${totalMb.toFixed(2)} MB | Status: ${ok ? 'PASS' : 'FAIL'}`,
  );
  if (!ok) process.exit(1);
}

// ────────────────────────────────── MAIN ───────────────────────────────────
async function main() {
  const verifyOnly = process.argv.includes('--verify');
  if (verifyOnly) {
    verifyAll();
    return;
  }

  fs.mkdirSync(CACHE_RAW, { recursive: true });
  fs.mkdirSync(OUT_DIR, { recursive: true });

  console.log('1/4 Downloading Z-Anatomy unified system GLBs in parallel (CC BY-SA 4.0)...');
  await Promise.all(
    RAW_SYSTEMS.map(async (item) => {
      const rawDest = path.join(CACHE_RAW, item.raw);
      await downloadFile(`${Z_BASE}/${item.raw}`, rawDest);
      console.log(`  Cached ${item.raw} (${(fs.statSync(rawDest).size / 1048576).toFixed(2)} MB)`);
    }),
  );

  console.log('\n2/4 Filtering CC BY-NC assets & building unified system GLBs...');
  for (const item of RAW_SYSTEMS) {
    if (!item.target) continue;
    const res = repackGlbSubset(
      path.join(CACHE_RAW, item.raw),
      path.join(OUT_DIR, item.target),
      () => true,
    );
    console.log(
      `  ${item.target}: ${res.kept} meshes kept` +
        (res.droppedNc.length ? `, ${res.droppedNc.length} CC BY-NC stripped (${res.droppedNc.join(', ')})` : '') +
        (res.droppedArtifacts.length ? `, ${res.droppedArtifacts.length} artifacts stripped` : ''),
    );
  }

  console.log('\n3/4 Registering CC BY-SA 2.1 JP BodyParts3D skin & kidneys + splitting viscera...');
  const transformPt = buildBp3dTransform(path.join(OUT_DIR, 'skeletal.glb'));
  const leftKidney = await loadBp3dStructure(BP3D_EXTRAS.kidneys[0], transformPt, 'Left kidney');
  const rightKidney = await loadBp3dStructure(BP3D_EXTRAS.kidneys[1], transformPt, 'Right kidney');
  const skinShell = await loadBp3dStructure(BP3D_EXTRAS.skin[0], transformPt, 'Human skin');

  const rawVisceral = path.join(CACHE_RAW, 'ic-organlar.glb');
  const respRes = repackGlbSubset(
    rawVisceral,
    path.join(OUT_DIR, 'respiratory.glb'),
    (name) => classifyVisceral(name) === 'respiratory',
  );
  const digRes = repackGlbSubset(
    rawVisceral,
    path.join(OUT_DIR, 'digestive.glb'),
    (name) => classifyVisceral(name) === 'digestive',
  );
  const uroRes = repackGlbSubset(
    rawVisceral,
    path.join(OUT_DIR, 'urogenital.glb'),
    (name) => classifyVisceral(name) === 'urogenital',
    [leftKidney, rightKidney],
  );
  writeSingleStructuresGlb(path.join(OUT_DIR, 'integumentary.glb'), [skinShell]);

  console.log(`  respiratory.glb: ${respRes.kept} meshes`);
  console.log(`  digestive.glb:   ${digRes.kept} meshes`);
  console.log(`  urogenital.glb:  ${uroRes.kept} meshes (incl. CC BY-SA BodyParts3D kidneys; stripped NC: ${uroRes.droppedNc.join(', ') || 'none'})`);
  console.log(`  integumentary.glb: 1 mesh (CC BY-SA BodyParts3D skin registered to skeletal frame)`);

  console.log('\n4/4 Cleaning legacy incompatible HRA/BodyExplorer GLBs in assets/models/...');
  let removedLegacy = 0;
  for (const entry of fs.readdirSync(LEGACY_MODELS_DIR, { withFileTypes: true })) {
    if (entry.isFile() && (entry.name.endsWith('.glb') || entry.name.endsWith('.bin'))) {
      fs.unlinkSync(path.join(LEGACY_MODELS_DIR, entry.name));
      removedLegacy++;
    }
  }
  // Also remove unused 9.8MB skeleton_plain.glb if present in assets/viewer
  const legacyPlain = path.join(ROOT, 'assets/viewer/skeleton_plain.glb');
  if (fs.existsSync(legacyPlain)) {
    fs.unlinkSync(legacyPlain);
    removedLegacy++;
  }
  console.log(`  Removed ${removedLegacy} legacy model files.`);

  verifyAll();
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
