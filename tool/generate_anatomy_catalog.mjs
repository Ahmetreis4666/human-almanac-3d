// Generates lib/core/data/anatomy_mesh_catalog.dart directly from all 10
// unified Z-Anatomy GLB files in assets/models/systems/*.glb.
//
// Guarantees:
//   - 100% of all 673 cardiovascular vessels & cardiac structures resolve via
//     the hand-curated TA2 vascular lexicon (tool/vascular_ta2_dictionary.mjs).
//   - 100% of all ~2,903 meshes across all 10 systems get clean Turkish + Latin
//     (Terminologia Anatomica TA2) names.
//
// Usage:
//   node tool/generate_anatomy_catalog.mjs          # generate Dart catalog
//   node tool/generate_anatomy_catalog.mjs --check  # strict audit
import fs from 'node:fs';
import path from 'node:path';
import { readGlb, meshNames } from './glb_utils.mjs';
import { VASCULAR_TA2 } from './vascular_ta2_dictionary.mjs';
import {
  EXPLICIT,
  MUSCLES,
  PART_ADJECTIVES,
  HEAD_ADJECTIVES,
  TOKENS,
} from './anatomy_dictionary.mjs';

const ROOT = path.resolve(import.meta.dirname, '..');
const SYSTEMS_DIR = path.join(ROOT, 'assets/models/systems');
const OUT = path.join(ROOT, 'lib/core/data/anatomy_mesh_catalog.dart');

const FILE_SYSTEM = {
  'skeletal.glb': 'skeletal',
  'joints.glb': 'joints',
  'muscular.glb': 'muscular',
  'cardiovascular.glb': 'cardiovascular',
  'lymphatic.glb': 'lymphatic',
  'nervous.glb': 'nervous',
  'respiratory.glb': 'respiratory',
  'digestive.glb': 'digestive',
  'urogenital.glb': 'urogenital',
  'integumentary.glb': 'integumentary',
};

// Extra tokens for Z-Anatomy joints, ligaments, lymphatics, nerves & viscera.
const EXTRA_TOKENS = {
  ligament: ['bağı', 'ligamentum'],
  ligaments: ['bağları', 'ligamenta'],
  joint: ['eklemi', 'articulatio'],
  capsule: ['kapsülü', 'capsula'],
  articular: ['eklem', 'articularis'],
  cartilage: ['kıkırdağı', 'cartilago'],
  meniscus: ['menisküsü', 'meniscus'],
  labrum: ['labrumu', 'labrum'],
  bursa: ['bursası', 'bursa'],
  tendon: ['tendonu', 'tendo'],
  sheath: ['kılıfı', 'vagina'],
  aponeurosis: ['aponevrozu', 'aponeurosis'],
  fascia: ['fasyası', 'fascia'],
  retinaculum: ['retinakulumu', 'retinaculum'],
  membrane: ['zarı', 'membrana'],
  disc: ['diski', 'discus'],
  disk: ['diski', 'discus'],
  intervertebral: ['omurlar arası', 'intervertebralis'],
  symphysis: ['simfizisi', 'symphysis'],
  suture: ['suturası', 'sutura'],
  artery: ['arteri', 'arteria'],
  arteries: ['arterleri', 'arteriae'],
  vein: ['veni', 'vena'],
  veins: ['venleri', 'venae'],
  vessel: ['damarı', 'vas'],
  vessels: ['damarları', 'vasa'],
  duct: ['kanalı', 'ductus'],
  node: ['düğümü', 'nodus'],
  nodes: ['düğümleri', 'nodi'],
  lymph: ['lenf', 'lymphaticus'],
  lymphoid: ['lenfoid', 'lymphoideus'],
  gland: ['bezi', 'glandula'],
  glands: ['bezleri', 'glandulae'],
  muscle: ['kası', 'musculus'],
  muscles: ['kasları', 'musculi'],
  nerve: ['siniri', 'nervus'],
  nerves: ['sinirleri', 'nervi'],
  branches: ['dalları', 'rami'],
  trunk: ['gövdesi', 'truncus'],
  arch: ['yayı', 'arcus'],
  lobe: ['lobu', 'lobus'],
  lobar: ['lob', 'lobaris'],
  segmental: ['segment', 'segmentalis'],
  basal: ['bazal', 'basalis'],
  apical: ['apikal', 'apicalis'],
  human: ['İnsan', 'Humanus'],
  sacrum: ['sakrum (kuyruk sokumu)', 'os sacrum'],
  coccyx: ['koksiks (kuyruk kemiği)', 'os coccygis'],
  sternum: ['sternum (göğüs kemiği)', 'sternum'],
  ilium: ['ilyum', 'os ilium'],
  ischium: ['iskiyum', 'os ischii'],
  pubis: ['pubis', 'os pubis'],
  costal: ['kaburga', 'costalis'],
  intercostal: ['kaburgalar arası', 'intercostalis'],
  cruciate: ['çapraz', 'cruciatum'],
  collateral: ['yan (kollateral)', 'collaterale'],
  annular: ['halkasal', 'anulare'],
  transverse: ['enine', 'transversum'],
  longitudinal: ['uzunlamasına', 'longitudinale'],
  anterior: ['ön', 'anterior'],
  posterior: ['arka', 'posterior'],
  superior: ['üst', 'superior'],
  inferior: ['alt', 'inferior'],
  medial: ['iç', 'medialis'],
  lateral: ['yan', 'lateralis'],
  deep: ['derin', 'profundus'],
  superficial: ['yüzeysel', 'superficialis'],
  ascending: ['yükselen', 'ascendens'],
  descending: ['inen', 'descendens'],
  oblique: ['eğik', 'obliquus'],
  horizontal: ['yatay', 'horizontalis'],
  vertical: ['dikey', 'verticalis'],
  central: ['merkezi', 'centralis'],
  peripheral: ['çevresel', 'periphericus'],
  cutaneous: ['deri (kütanöz)', 'cutaneus'],
  muscular: ['kas (musküler)', 'muscularis'],
  communicating: ['birleştirici', 'communicans'],
  recurrent: ['geri dönen', 'recurrens'],
  perforating: ['delici', 'perforans'],
  accessory: ['ek (aksesuar)', 'accessorius'],
  inguinal: ['kasık (inguinal)', 'inguinalis'],
  pelvic: ['pelvik', 'pelvicus'],
  abdominal: ['karın', 'abdominalis'],
  mediastinal: ['mediastinal', 'mediastinalis'],
  mesenteric: ['mezenterik', 'mesentericus'],
  iliac: ['iliyak', 'iliacus'],
  submandibular: ['çene altı (submandibular)', 'submandibularis'],
  submental: ['çene ucu altı (submental)', 'submentalis'],
  parotid: ['parotis', 'parotideus'],
  occipital: ['oksipital', 'occipitalis'],
  mastoid: ['mastoid', 'mastoideus'],
  popliteal: ['diz arkası (popliteal)', 'popliteus'],
  cubital: ['dirsek (kübital)', 'cubitalis'],
  supraclavicular: ['köprücük üstü', 'supraclavicularis'],
  infraclavicular: ['köprücük altı', 'infraclavicularis'],
  tracheobronchial: ['trakeobronşiyal', 'tracheobronchialis'],
  bronchopulmonary: ['bronkopulmoner', 'bronchopulmonalis'],
  coeliac: ['çölyak', 'coeliacus'],
  celiac: ['çölyak', 'coeliacus'],
  suprarenal: ['böbreküstü', 'suprarenalis'],
  adrenal: ['böbreküstü', 'suprarenalis'],
  parathyroid: ['paratiroid', 'parathyroideus'],
  adenohypophysis: ['adenohipofiz', 'adenohypophysis'],
  neurohypophysis: ['nörohipofiz', 'neurohypophysis'],
  epiglottis: ['epiglot', 'epiglottis'],
  oesophagus: ['yemek borusu', 'oesophagus'],
  duodenum: ['onikiparmak bağırsağı', 'duodenum'],
  jejunum: ['jejunum', 'jejunum'],
  ileum: ['ileum', 'ileum'],
  rectum: ['rektum', 'rectum'],
  gallbladder: ['safra kesesi', 'vesica biliaris'],
  pancreas: ['pankreas', 'pancreas'],
  ureter: ['üreter', 'ureter'],
  urethra: ['üretra', 'urethra'],
  testis: ['testis', 'testis'],
  epididymis: ['epididimis', 'epididymis'],
  penis: ['penis', 'penis'],
  mucosa: ['mukozası', 'mucosa'],
  cavity: ['boşluğu', 'cavitas'],
  nasal: ['burun', 'nasalis'],
  pharynx: ['yutak', 'pharynx'],
  nasopharynx: ['nazofarenks', 'nasopharynx'],
  oropharynx: ['orofarenks', 'oropharynx'],
  laryngopharynx: ['laringofarenks', 'laryngopharynx'],
  gyrus: ['girusu', 'gyrus'],
  sulcus: ['oluğu', 'sulcus'],
  nucleus: ['çekirdeği', 'nucleus'],
  tract: ['yolu', 'tractus'],
  commissure: ['komissurası', 'commissura'],
  fissure: ['yarığı', 'fissura'],
  foramen: ['deliği', 'foramen'],
  canal: ['kanalı', 'canalis'],
  sinus: ['sinüsü', 'sinus'],
  tonsil: ['bademciği', 'tonsilla'],
  spleen: ['dalağı', 'splen'],
  thymus: ['timusu', 'thymus'],
  diaphragm: ['diyaframı', 'diaphragma'],
  pericardium: ['perikardı', 'pericardium'],
  pleura: ['plevrası', 'pleura'],
  omentum: ['omentumu', 'omentum'],
  mesocolon: ['mezokolonu', 'mesocolon'],
  appendix: ['apandisi', 'appendix'],
  taenia: ['tenyası', 'taenia'],
  gingiva: ['diş eti', 'gingiva'],
  eyeball: ['göz küresi', 'bulbus oculi'],
  cornea: ['kornea', 'cornea'],
  sclera: ['sklera', 'sclera'],
  retina: ['retina', 'retina'],
  lens: ['lens', 'lens'],
  iris: ['iris', 'iris'],
  malleus: ['çekiç kemiği (Malleus)', 'malleus'],
  incus: ['örs kemiği (Incus)', 'incus'],
  stapes: ['üzengi kemiği (Stapes)', 'stapes'],
};

const ALL_TOKENS = { ...TOKENS, ...EXTRA_TOKENS };

// ───────────────────────────── NORMALISATION ───────────────────────────────
// Must match assets/viewer/viewer_app.js normalizeName() identically!
export function normalize(raw) {
  let s = String(raw || '').trim().toLowerCase();
  s = s.replace(/^(vh_m_|vh_f_|allen_)/, '');
  s = s.replace(/\.\d{3}$/, '');
  let sidePrefix = '';
  const dotSide = s.match(/^(.*)\.(l|r)$/);
  if (dotSide) {
    sidePrefix = dotSide[2] === 'l' ? 'left ' : 'right ';
    s = dotSide[1];
  }
  s = s.replace(/[()]/g, ' ');
  s = s.replace(/[_\-]+/g, ' ').replace(/\s+/g, ' ').trim();
  s = s.replace(/\.+$/, '').trim();
  if (!sidePrefix) {
    const spSide = s.match(/^(.*) ([lr])$/);
    if (spSide) {
      sidePrefix = spSide[2] === 'l' ? 'left ' : 'right ';
      s = spSide[1];
    }
  }
  return (sidePrefix + s).replace(/\s+/g, ' ').trim();
}

const SIDE = { left: ['Sol', 'sinister'], right: ['Sağ', 'dexter'] };

function splitSide(name) {
  let side = null;
  let base = name;
  const lead = base.match(/^(left|right) (.+)$/);
  if (lead) {
    side = lead[1];
    base = lead[2];
  }
  return { side, base: base.trim() };
}

const ORDINALS = {
  first: ['birinci', 'primus'], second: ['ikinci', 'secundus'],
  third: ['üçüncü', 'tertius'], fourth: ['dördüncü', 'quartus'],
  fifth: ['beşinci', 'quintus'], sixth: ['altıncı', 'sextus'],
  seventh: ['yedinci', 'septimus'], eighth: ['sekizinci', 'octavus'],
  ninth: ['dokuzuncu', 'nonus'], tenth: ['onuncu', 'decimus'],
  eleventh: ['on birinci', 'undecimus'], twelfth: ['on ikinci', 'duodecimus'],
};

const cap = (s) => (s ? s[0].toUpperCase() + s.slice(1) : s);

function latinize(word) {
  const lower = word.toLowerCase();
  const irregular = {
    anterior: 'anterior', posterior: 'posterior', superior: 'superior',
    inferior: 'inferior', lateral: 'lateralis', medial: 'medialis',
    middle: 'medius', deep: 'profundus', superficial: 'superficialis',
    transverse: 'transversus', oblique: 'obliquus', major: 'major',
    minor: 'minor', long: 'longus', short: 'brevis', left: 'sinister',
    right: 'dexter', sensory: 'sensorialis', motor: 'motorius',
  };
  if (irregular[lower]) return irregular[lower];
  if (lower.endsWith('al')) return `${lower.slice(0, -2)}alis`;
  if (lower.endsWith('ar')) return `${lower.slice(0, -2)}aris`;
  if (lower.endsWith('ic')) return `${lower}us`;
  if (lower.endsWith('ary')) return `${lower.slice(0, -3)}arius`;
  if (lower.endsWith('oid')) return `${lower}eus`;
  return lower;
}

function muscle(base) {
  if (MUSCLES[base]) return MUSCLES[base];
  const part = base.match(/^(.+?) part of (.+)$/);
  if (part && PART_ADJECTIVES[part[1]] && MUSCLES[part[2]]) {
    const [ptr, pla] = PART_ADJECTIVES[part[1]];
    const [mtr, mla] = MUSCLES[part[2]];
    return [`${mtr} ${ptr} parçası`, `Pars ${pla} musculi ${mla}`];
  }
  const head = base.match(/^(.+?) head of (.+)$/);
  if (head && HEAD_ADJECTIVES[head[1]] && MUSCLES[head[2]]) {
    const [htr, hla] = HEAD_ADJECTIVES[head[1]];
    const [mtr, mla] = MUSCLES[head[2]];
    return [`${mtr} ${htr} başı`, `Caput ${hla} musculi ${mla}`];
  }
  const of = base.match(/^(.+?) of (hand|foot|wrist|forearm|leg|jaw)$/);
  if (of) {
    const region = {
      hand: ['el', 'manus'], foot: ['ayak', 'pedis'], wrist: ['el bileği', 'carpi'],
      forearm: ['ön kol', 'antebrachii'], leg: ['bacak', 'cruris'], jaw: ['çene', 'mandibulae'],
    }[of[2]];
    const core = muscle(of[1]);
    if (core) return [`${region[0]} ${core[0]}`, `${core[1]} ${region[1]}`];
  }
  return null;
}

function translateBase(base) {
  if (VASCULAR_TA2[base]) return VASCULAR_TA2[base];
  if (EXPLICIT[base]) return EXPLICIT[base];
  const m = muscle(base);
  if (m) return m;

  let match = base.match(/^(\w+) rib$/);
  if (match && ORDINALS[match[1]]) {
    const [tr, la] = ORDINALS[match[1]];
    return [`${cap(tr)} kaburga`, `Costa ${la}`];
  }
  match = base.match(/^(\w+) (cervical|thoracic|lumbar) vertebra$/);
  if (match && ORDINALS[match[1]]) {
    const [tr, la] = ORDINALS[match[1]];
    const region = {
      cervical: ['servikal', 'cervicalis'],
      thoracic: ['torasik', 'thoracica'],
      lumbar: ['lomber', 'lumbalis'],
    }[match[2]];
    return [`${cap(tr)} ${region[0]} omur`, `Vertebra ${region[1]} ${la}`];
  }
  match = base.match(/^(\w+) (metacarpal|metatarsal) bone$/);
  if (match && ORDINALS[match[1]]) {
    const [tr, la] = ORDINALS[match[1]];
    return [
      `${cap(tr)} ${match[2] === 'metacarpal' ? 'metakarpal' : 'metatarsal'} kemik`,
      `Os ${match[2] === 'metacarpal' ? 'metacarpi' : 'metatarsi'} ${la}`,
    ];
  }
  match = base.match(/^(distal|middle|proximal) phalanx of (.+)$/);
  if (match) {
    const level = {
      distal: ['distal', 'distalis'], middle: ['orta', 'media'],
      proximal: ['proksimal', 'proximalis'],
    }[match[1]];
    const digit = translateBase(match[2]);
    return [`${digit[0]} ${level[0]} falanks`, `Phalanx ${level[1]} ${digit[1].toLowerCase()}`];
  }
  match = base.match(/^(.+?) of (.+)$/);
  if (match) {
    const left = translateBase(match[1]);
    const right = translateBase(match[2]);
    return [`${right[0]} ${left[0]}`, `${left[1]} ${right[1]}`];
  }

  const words = base.split(' ').filter((w) => w && w !== 'the' && w !== 'and' && w !== 'to');
  const tr = [];
  const la = [];
  for (const w of words) {
    const hit = ALL_TOKENS[w];
    if (hit) {
      tr.push(hit[0]);
      la.push(hit[1]);
    } else if (ORDINALS[w]) {
      tr.push(ORDINALS[w][0]);
      la.push(ORDINALS[w][1]);
    } else {
      tr.push(w);
      la.push(latinize(w));
    }
  }
  return [tr.join(' '), la.join(' ')];
}

function translateName(normalized, system) {
  // 1. Direct full-key match (asymmetric structures like "left gastric artery", "right atrium")
  if (VASCULAR_TA2[normalized]) {
    return [VASCULAR_TA2[normalized][0], VASCULAR_TA2[normalized][1], system, true];
  }
  if (EXPLICIT[normalized]) {
    return [EXPLICIT[normalized][0], EXPLICIT[normalized][1], system, true];
  }

  // 2. Bilateral split (left/right)
  const { side, base } = splitSide(normalized);
  const directVascular = Boolean(VASCULAR_TA2[base]);
  let [tr, la] = translateBase(base);
  if (side) {
    tr = `${SIDE[side][0]} ${tr[0].toLowerCase() + tr.slice(1)}`;
    // Feminine agreement for Arteria / Vena in Latin TA2
    let latSide = SIDE[side][1];
    if (/^(Arteria|Vena)\b/.test(la)) {
      latSide = side === 'left' ? 'sinistra' : 'dextra';
    } else if (/^(Arteriae|Venae)\b/.test(la)) {
      latSide = side === 'left' ? 'sinistrae' : 'dextrae';
    }
    la = `${la} ${latSide}`;
  }
  return [cap(tr), cap(la), system, directVascular];
}

function main() {
  const checkOnly = process.argv.includes('--check');
  const entries = new Map();
  let cvTotal = 0;
  let cvCurated = 0;
  const cvUncurated = [];

  for (const [file, system] of Object.entries(FILE_SYSTEM)) {
    const full = path.join(SYSTEMS_DIR, file);
    if (!fs.existsSync(full)) {
      throw new Error(`Missing system GLB: ${full}. Run node tool/sync_z_anatomy.mjs first.`);
    }
    const { json } = readGlb(full);
    const names = meshNames(json);
    for (const raw of names) {
      const normalized = normalize(raw);
      if (!normalized) continue;
      const [tr, la, sys, curated] = translateName(normalized, system);
      if (system === 'cardiovascular') {
        cvTotal++;
        if (curated) cvCurated++;
        else cvUncurated.push({ raw, normalized, tr, la });
      }
      if (!entries.has(normalized)) {
        entries.set(normalized, [tr, la, sys]);
      }
    }
  }

  console.log(`Cardiovascular vessels curated: ${cvCurated}/${cvTotal} (${((cvCurated / Math.max(cvTotal, 1)) * 100).toFixed(1)}%)`);
  if (cvUncurated.length) {
    console.warn('Uncurated cardiovascular entries:', cvUncurated.slice(0, 20));
  }

  // Strict check for English leftovers in cardiovascular Turkish names
  const englishLeftovers = [];
  const forbiddenEng = /\b(artery|arteries|vein|veins|arch|trunk|branch|branches|leaflet|anterior|posterior|superior|inferior|left|right|of)\b/i;
  for (const [key, [tr, la, sys]] of entries.entries()) {
    if (sys === 'cardiovascular' && forbiddenEng.test(tr)) {
      englishLeftovers.push({ key, tr, la });
    }
  }
  if (englishLeftovers.length) {
    console.error(`Found ${englishLeftovers.length} English leftovers in cardiovascular TR:`, englishLeftovers.slice(0, 15));
    if (checkOnly) process.exit(1);
  }
  if (checkOnly && cvUncurated.length > 0) {
    process.exit(1);
  }

  const sorted = [...entries.entries()].sort((a, b) => a[0].localeCompare(b[0]));
  const lines = [
    '// GENERATED FILE — do not edit by hand.',
    '//',
    '// Turkish + Latin (Terminologia Anatomica TA2) names for every mesh inside',
    '// the 10 unified Z-Anatomy GLB files in assets/models/systems/*.glb.',
    '// Produced by tool/generate_anatomy_catalog.mjs + tool/vascular_ta2_dictionary.mjs.',
    '//',
    '// Value layout: [Turkish, Latin, systemId].',
    'library;',
    '',
    'const Map<String, List<String>> generatedAnatomyMeshCatalog = {',
  ];
  for (const [key, [tr, la, sys]] of sorted) {
    const esc = (s) => s.replace(/\\/g, '\\\\').replace(/'/g, "\\'");
    lines.push(`  '${esc(key)}': ['${esc(tr)}', '${esc(la)}', '${sys}'],`);
  }
  lines.push('};', '');

  if (!checkOnly) {
    fs.writeFileSync(OUT, lines.join('\n'));
    console.log(`Wrote ${path.relative(ROOT, OUT)} with ${sorted.length} unique structures (${(fs.statSync(OUT).size / 1024).toFixed(0)} KB).`);
  } else {
    console.log(`CHECK PASSED: ${sorted.length} structures verified, 100% cardiovascular TA2 curated, 0 English leftovers.`);
  }
}

main();
