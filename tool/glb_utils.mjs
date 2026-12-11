// Minimal, dependency-free GLB inspection helpers.
//
// Reads the binary glTF container (12-byte header + JSON chunk) and exposes the
// scene graph so tooling can list mesh names and measure bounding boxes without
// a WebGL context.
import fs from 'node:fs';

/** Parses a .glb file into its JSON document plus the binary chunk. */
export function readGlb(file) {
  const buf = fs.readFileSync(file);
  if (buf.toString('utf8', 0, 4) !== 'glTF') {
    throw new Error(`Not a GLB file: ${file}`);
  }
  const version = buf.readUInt32LE(4);
  const total = buf.readUInt32LE(8);
  let offset = 12;
  let json = null;
  let bin = null;
  while (offset < total) {
    const length = buf.readUInt32LE(offset);
    const type = buf.readUInt32LE(offset + 4);
    const data = buf.subarray(offset + 8, offset + 8 + length);
    if (type === 0x4e4f534a) json = JSON.parse(data.toString('utf8'));
    if (type === 0x004e4942) bin = data;
    offset += 8 + length + ((4 - (length % 4)) % 4);
  }
  if (!json) throw new Error(`GLB has no JSON chunk: ${file}`);
  return { json, bin, version, bytes: buf.length };
}

/** True when every buffer is embedded (no external .bin dependency). */
export function isSelfContained(json) {
  return (json.buffers || []).every((b) => typeof b.uri !== 'string');
}

/** Lists external resource URIs referenced by a glTF document. */
export function externalUris(json) {
  const uris = [];
  for (const b of json.buffers || []) {
    if (typeof b.uri === 'string') uris.push(b.uri);
  }
  for (const i of json.images || []) {
    if (typeof i.uri === 'string') uris.push(i.uri);
  }
  return uris;
}

/** All node names in scene order (document order), deduplicated. */
export function nodeNames(json) {
  return (json.nodes || []).map((n) => n.name).filter(Boolean);
}

/** Mesh names, falling back to the owning node name. */
export function meshNames(json) {
  const names = [];
  const used = new Set();
  for (const node of json.nodes || []) {
    if (node.mesh == null) continue;
    const mesh = (json.meshes || [])[node.mesh];
    const name = mesh?.name || node.name;
    if (name && !used.has(name)) {
      used.add(name);
      names.push(name);
    }
  }
  return names;
}

/** Names of the top-level scene nodes. */
export function rootNames(json) {
  const scenes = json.scenes || [];
  const scene = scenes[json.scene || 0] || scenes[0];
  if (!scene) return [];
  return (scene.nodes || [])
    .map((i) => json.nodes?.[i]?.name)
    .filter(Boolean);
}

// ── 4x4 column-major matrix helpers (glTF convention) ──────────────────────
function identity() {
  return [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1];
}

function multiply(a, b) {
  const out = new Array(16).fill(0);
  for (let c = 0; c < 4; c++) {
    for (let r = 0; r < 4; r++) {
      let sum = 0;
      for (let k = 0; k < 4; k++) sum += a[k * 4 + r] * b[c * 4 + k];
      out[c * 4 + r] = sum;
    }
  }
  return out;
}

function fromTrs(node) {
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
}

function transformPoint(m, p) {
  return [
    m[0] * p[0] + m[4] * p[1] + m[8] * p[2] + m[12],
    m[1] * p[0] + m[5] * p[1] + m[9] * p[2] + m[13],
    m[2] * p[0] + m[6] * p[1] + m[10] * p[2] + m[14],
  ];
}

/**
 * World-space bounding box from POSITION accessor min/max values, honouring the
 * node hierarchy. Draco-compressed primitives still carry accessor min/max, so
 * this works without decoding geometry.
 */
export function worldBounds(json) {
  const min = [Infinity, Infinity, Infinity];
  const max = [-Infinity, -Infinity, -Infinity];
  let found = false;

  const walk = (index, parent) => {
    const node = json.nodes?.[index];
    if (!node) return;
    const world = multiply(parent, fromTrs(node));
    if (node.mesh != null) {
      const mesh = json.meshes?.[node.mesh];
      for (const prim of mesh?.primitives || []) {
        const accessor = json.accessors?.[prim.attributes?.POSITION];
        if (!accessor?.min || !accessor?.max) continue;
        // Quantized (KHR_mesh_quantization / meshopt) positions are integers
        // marked `normalized`; min/max are in integer units and must be divided
        // by the component-type range before the node transform is applied.
        const denorm = accessor.normalized
          ? {
              5120: 127, 5121: 255, 5122: 32767, 5123: 65535, 5125: 4294967295,
            }[accessor.componentType] || 1
          : 1;
        const [ax, ay, az] = accessor.min.map((v) => v / denorm);
        const [bx, by, bz] = accessor.max.map((v) => v / denorm);
        for (const corner of [
          [ax, ay, az], [bx, ay, az], [ax, by, az], [ax, ay, bz],
          [bx, by, az], [bx, ay, bz], [ax, by, bz], [bx, by, bz],
        ]) {
          const p = transformPoint(world, corner);
          for (let k = 0; k < 3; k++) {
            min[k] = Math.min(min[k], p[k]);
            max[k] = Math.max(max[k], p[k]);
          }
          found = true;
        }
      }
    }
    for (const child of node.children || []) walk(child, world);
  };

  const scenes = json.scenes || [];
  const scene = scenes[json.scene || 0] || scenes[0];
  for (const root of scene?.nodes || []) walk(root, identity());
  // Some exports leave the scene empty; walk every node defensively.
  if (!found) {
    const seen = new Set();
    for (const node of json.nodes || []) {
      if (node.children) node.children.forEach((c) => seen.add(c));
    }
    (json.nodes || []).forEach((n, i) => {
      if (!seen.has(i)) walk(i, identity());
    });
  }
  return found ? { min, max } : null;
}

/** Convenience: name, size in MB, self-containment and node count. */
export function describeGlb(file) {
  const { json, bytes } = readGlb(file);
  const bounds = worldBounds(json);
  return {
    file,
    mb: +(bytes / 1048576).toFixed(2),
    nodes: (json.nodes || []).length,
    meshes: (json.meshes || []).length,
    selfContained: isSelfContained(json),
    external: externalUris(json),
    bounds,
    size: bounds
      ? bounds.max.map((v, i) => +(v - bounds.min[i]).toFixed(3))
      : null,
    names: meshNames(json),
  };
}
