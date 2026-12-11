// Builds the models that the HRA reference-organ library does not publish:
// stomach, oesophagus, gallbladder and the peripheral nerve tree.
//
// Source: BodyParts3D 4.3 (Database Center for Life Science, CC BY-SA 2.1 JP),
// full-resolution OBJ meshes with FMA concept ids and English names.
// https://dbarchive.biosciencedbc.jp/en/bodyparts3d/
//
// BodyParts3D is right-handed, Z-up, millimetres, feet near z = 0. HRA is
// right-handed, Y-up, metres, feet at y ≈ -0.913. The conversion below maps the
// whole BodyParts3D figure onto the HRA male skin envelope, so a stomach built
// here sits under the HRA liver instead of floating in its own frame.
//
// Output (self-contained binary glTF, no external .bin):
//   assets/models/stomach_male.glb
//   assets/models/esophagus_male.glb
//   assets/models/gallbladder_male.glb
//   assets/models/nervous_system_male.glb   (every peripheral nerve mesh)
//
// Usage: node tool/build_bodyparts3d_models.mjs
import fs from 'node:fs';
import path from 'node:path';
import { readGlb, worldBounds } from './glb_utils.mjs';

const ROOT = path.resolve(import.meta.dirname, '..');
const OUT_DIR = path.join(ROOT, 'assets/models');
const CACHE_DIR = path.join(ROOT, 'tool/.cache/bodyparts3d43');
const MEDIA =
  'https://media.githubusercontent.com/media/olivercase/body_parts_3d_api/main';
const FILE_LIST =
  'https://data.jsdelivr.com/v1/packages/gh/olivercase/body_parts_3d_api@main?structure=flat';

// BodyParts3D skin bounds (mm), read from the mesh header. Used as the
// registration reference for the whole BodyParts3D figure.
const BP3D_BOUNDS = {
  min: [-334.119, -246.783, -78.1112],
  max: [332.825, 45.2476, 1641.36],
};

/** Reads the HRA male skin envelope, the target frame. */
function hraBodyFrame() {
  const { json } = readGlb(path.join(OUT_DIR, 'skin_male.glb'));
  const b = worldBounds(json);
  if (!b) throw new Error('skin_male.glb has no measurable geometry');
  return b;
}

/** Builds the BodyParts3D (mm, Z-up) -> HRA (m, Y-up) transform. */
function registration() {
  const hra = hraBodyFrame();
  const bpHeight = BP3D_BOUNDS.max[2] - BP3D_BOUNDS.min[2];
  const hraHeight = hra.max[1] - hra.min[1];
  const scale = hraHeight / bpHeight;
  const cx = (BP3D_BOUNDS.min[0] + BP3D_BOUNDS.max[0]) / 2;
  const cy = (BP3D_BOUNDS.min[1] + BP3D_BOUNDS.max[1]) / 2;
  return {
    scale,
    cx,
    cy,
    feetOffset: hra.min[1],
    zCenter: (hra.min[2] + hra.max[2]) / 2,
    hra,
  };
}

function transformPoint(p, t) {
  // Z-up -> Y-up, then scale to metres and register onto the HRA body.
  return [
    (p[0] - t.cx) * t.scale,
    (p[2] - BP3D_BOUNDS.min[2]) * t.scale + t.feetOffset,
    (-p[1] + t.cy) * t.scale + t.zCenter,
  ];
}

function transformNormal(n) {
  return [n[0], n[2], -n[1]];
}

// ─────────────────────────────── OBJ PARSER ────────────────────────────────
function parseObj(text) {
  const positions = [];
  const normals = [];
  const indices = [];
  const indexCache = new Map();

  const resolve = (token) => {
    // `v`, `v/vt`, `v//vn`, `v/vt/vn`
    const [vRaw, , nRaw] = token.split('/');
    const v = parseInt(vRaw, 10) - 1;
    const n = nRaw ? parseInt(nRaw, 10) - 1 : -1;
    const key = `${v}/${n}`;
    if (indexCache.has(key)) return indexCache.get(key);
    const pos = positions[v];
    if (!pos) throw new Error(`OBJ face references missing vertex ${v}`);
    const normal = n >= 0 ? normals[n] : null;
    // OBJ vertices are shared with different normals in this dataset only when
    // the seam is hard; keep it simple and always append a corner.
    positions.out = positions.out || [];
    positions.out.push(pos);
    normals.out = normals.out || [];
    normals.out.push(normal || [0, 0, 0]);
    const newIndex = positions.out.length - 1;
    indexCache.set(key, newIndex);
    return newIndex;
  };

  for (const line of text.split('\n')) {
    if (line.startsWith('v ')) {
      const [, x, y, z] = line.trim().split(/\s+/);
      positions.push([+x, +y, +z]);
    } else if (line.startsWith('vn ')) {
      const [, x, y, z] = line.trim().split(/\s+/);
      normals.push([+x, +y, +z]);
    } else if (line.startsWith('f ')) {
      const parts = line.trim().split(/\s+/).slice(1);
      const corners = parts.map(resolve);
      // Fan-triangulate (OBJ files from this source are triangles already).
      for (let i = 1; i + 1 < corners.length; i++) {
        indices.push(corners[0], corners[i], corners[i + 1]);
      }
    }
  }
  return { positions: positions.out || [], normals: normals.out || [], indices };
}

// ─────────────────────────────── GLB WRITER ────────────────────────────────
function align4(n) {
  return (4 - (n % 4)) % 4;
}

/** Writes one mesh per structure into a single self-contained GLB. */
function writeGlb(file, structures) {
  const chunks = [];
  let offset = 0;

  const bufferViews = [];
  const accessors = [];
  const meshes = [];
  const nodes = [];

  for (const structure of structures) {
    const { name, positions, normals, indices } = structure;
    if (!positions.length || !indices.length) continue;

    const posBytes = Buffer.from(new Float32Array(positions.flat()).buffer);
    const nrmBytes = Buffer.from(new Float32Array(normals.flat()).buffer);
    const idxBytes = Buffer.from(new Uint32Array(indices).buffer);

    const posView = bufferViews.length;
    bufferViews.push({ buffer: 0, byteOffset: offset, byteLength: posBytes.length, target: 34962 });
    chunks.push(posBytes); offset += posBytes.length;
    const nrmView = bufferViews.length;
    bufferViews.push({ buffer: 0, byteOffset: offset, byteLength: nrmBytes.length, target: 34962 });
    chunks.push(nrmBytes); offset += nrmBytes.length;
    const idxView = bufferViews.length;
    bufferViews.push({ buffer: 0, byteOffset: offset, byteLength: idxBytes.length, target: 34963 });
    chunks.push(idxBytes); offset += idxBytes.length;

    let min = [Infinity, Infinity, Infinity];
    let max = [-Infinity, -Infinity, -Infinity];
    for (const p of positions) {
      for (let k = 0; k < 3; k++) {
        min[k] = Math.min(min[k], p[k]);
        max[k] = Math.max(max[k], p[k]);
      }
    }

    const posAccessor = accessors.length;
    accessors.push({
      bufferView: posView,
      componentType: 5126,
      count: positions.length,
      type: 'VEC3',
      min,
      max,
    });
    const nrmAccessor = accessors.length;
    accessors.push({
      bufferView: nrmView,
      componentType: 5126,
      count: normals.length,
      type: 'VEC3',
    });
    const idxAccessor = accessors.length;
    accessors.push({
      bufferView: idxView,
      componentType: 5125,
      count: indices.length,
      type: 'SCALAR',
    });

    const meshIndex = meshes.length;
    meshes.push({
      name,
      primitives: [
        {
          attributes: { POSITION: posAccessor, NORMAL: nrmAccessor },
          indices: idxAccessor,
          mode: 4,
        },
      ],
    });
    nodes.push({ name, mesh: meshIndex });
  }

  // Pad each buffer together, then align the final BIN chunk.
  const bin = Buffer.concat(chunks);
  const binPad = Buffer.alloc(align4(bin.length));
  const binChunk = Buffer.concat([bin, binPad]);

  const json = {
    asset: {
      version: '2.0',
      generator: 'human_almanac_3d / BodyParts3D 4.3 converter',
      copyright:
        'BodyParts3D, (c) The Database Center for Life Science, CC BY-SA 2.1 Japan',
    },
    scene: 0,
    scenes: [{ name: path.basename(file, '.glb'), nodes: nodes.map((_, i) => i) }],
    nodes,
    meshes,
    accessors,
    bufferViews,
    buffers: [{ byteLength: binChunk.length }],
  };

  let jsonChunk = Buffer.from(JSON.stringify(json), 'utf8');
  jsonChunk = Buffer.concat([jsonChunk, Buffer.alloc(align4(jsonChunk.length), 0x20)]);

  const header = Buffer.alloc(12);
  header.write('glTF', 0, 'utf8');
  header.writeUInt32LE(2, 4);
  header.writeUInt32LE(12 + 8 + jsonChunk.length + 8 + binChunk.length, 8);

  const jsonHeader = Buffer.alloc(8);
  jsonHeader.writeUInt32LE(jsonChunk.length, 0);
  jsonHeader.writeUInt32LE(0x4e4f534a, 4);

  const binHeader = Buffer.alloc(8);
  binHeader.writeUInt32LE(binChunk.length, 0);
  binHeader.writeUInt32LE(0x004e4942, 4);

  fs.writeFileSync(file, Buffer.concat([header, jsonHeader, jsonChunk, binHeader, binChunk]));
}

// ─────────────────────────────── DOWNLOAD ──────────────────────────────────
async function fetchMeshList() {
  const cached = path.join(CACHE_DIR, 'meshes.json');
  if (fs.existsSync(cached)) {
    return JSON.parse(fs.readFileSync(cached, 'utf8'));
  }
  const res = await fetch(FILE_LIST);
  if (!res.ok) throw new Error(`Mesh list failed: ${res.status}`);
  const data = await res.json();
  const meshes = (data.files || [])
    .filter((f) => f.name.startsWith('/meshes/') && f.name.endsWith('.obj'))
    .map((f) => f.name);
  fs.mkdirSync(CACHE_DIR, { recursive: true });
  fs.writeFileSync(cached, JSON.stringify(meshes, null, 2));
  return meshes;
}

function labelFromPath(p) {
  const base = decodeURIComponent(path.basename(p, '.obj'));
  const match = base.match(/^FJ\d+[A-Z]?_BP\d+_FMA\d+_(.+)$/);
  return match ? match[1].replace(/_/g, ' ') : base;
}

async function downloadMesh(meshPath) {
  const name = path.basename(meshPath);
  const dest = path.join(CACHE_DIR, name);
  if (fs.existsSync(dest) && fs.statSync(dest).size > 100) return dest;
  const res = await fetch(MEDIA + meshPath);
  if (!res.ok) throw new Error(`HTTP ${res.status} for ${meshPath}`);
  const buf = Buffer.from(await res.arrayBuffer());
  if (buf.toString('utf8', 0, 20).startsWith('version https://git-lfs')) {
    throw new Error(`LFS pointer returned for ${name}`);
  }
  fs.writeFileSync(dest, buf);
  return dest;
}

function byConcept(meshes, fma) {
  return meshes.find((m) => m.includes(`_FMA${fma}_`));
}

async function buildOne(meshes, fma, outName, t) {
  const meshPath = byConcept(meshes, fma);
  if (!meshPath) throw new Error(`No BodyParts3D mesh for FMA${fma}`);
  const file = await downloadMesh(meshPath);
  const parsed = parseObj(fs.readFileSync(file, 'utf8'));
  const name = labelFromPath(meshPath);
  writeGlb(path.join(OUT_DIR, outName), [
    {
      name,
      positions: parsed.positions.map((p) => transformPoint(p, t)),
      normals: parsed.normals.map(transformNormal),
      indices: parsed.indices,
    },
  ]);
  console.log(
    `OK   ${outName} — ${parsed.positions.length} verts, ${parsed.indices.length / 3} tris (${name})`,
  );
}

async function buildNerves(meshes, t) {
  const nerves = meshes.filter((m) =>
    /nerve|plexus|ganglion/i.test(labelFromPath(m)),
  );
  console.log(`Peripheral nerve meshes found: ${nerves.length}`);
  const structures = [];
  let done = 0;
  for (const meshPath of nerves) {
    try {
      const file = await downloadMesh(meshPath);
      const parsed = parseObj(fs.readFileSync(file, 'utf8'));
      if (!parsed.positions.length) continue;
      const positions = parsed.positions.map((p) => transformPoint(p, t));
      // A handful of digital-branch meshes in BodyParts3D are stored off-body;
      // drop anything that does not fall inside the registered body envelope.
      let minY = Infinity, maxY = -Infinity, maxAbsX = 0, maxAbsZ = 0;
      for (const [x, y, z] of positions) {
        minY = Math.min(minY, y);
        maxY = Math.max(maxY, y);
        maxAbsX = Math.max(maxAbsX, Math.abs(x));
        maxAbsZ = Math.max(maxAbsZ, Math.abs(z));
      }
      if (minY < -0.02 || maxY > 0.95 || maxAbsX > 0.4 || maxAbsZ > 0.3) {
        console.warn(`  off-body mesh dropped: ${labelFromPath(meshPath)}`);
        continue;
      }
      structures.push({
        name: labelFromPath(meshPath),
        positions,
        normals: parsed.normals.map(transformNormal),
        indices: parsed.indices,
      });
    } catch (err) {
      console.warn(`  skip ${path.basename(meshPath)}: ${err.message}`);
    }
    done++;
    if (done % 40 === 0) console.log(`  … ${done}/${nerves.length}`);
  }
  writeGlb(path.join(OUT_DIR, 'nervous_system_male.glb'), structures);
  console.log(`OK   nervous_system_male.glb — ${structures.length} named nerves`);
}

async function main() {
  fs.mkdirSync(CACHE_DIR, { recursive: true });
  const t = registration();
  console.log(
    `Registration: BodyParts3D -> HRA male skin, scale ${t.scale.toFixed(5)}, ` +
      `feet ${t.feetOffset.toFixed(3)}, z centre ${t.zCenter.toFixed(3)}`,
  );
  const meshes = await fetchMeshList();
  console.log(`BodyParts3D 4.3 mesh list: ${meshes.length} OBJ files`);

  await buildOne(meshes, 7148, 'stomach_male.glb', t);
  await buildOne(meshes, 7131, 'esophagus_male.glb', t);
  await buildOne(meshes, 7202, 'gallbladder_male.glb', t);
  await buildNerves(meshes, t);

  for (const name of ['stomach', 'esophagus', 'gallbladder', 'nervous_system']) {
    const female = path.join(OUT_DIR, `${name}_female.glb`);
    fs.copyFileSync(path.join(OUT_DIR, `${name}_male.glb`), female);
  }
  console.log('Copied female variants (same reference mesh).');
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
