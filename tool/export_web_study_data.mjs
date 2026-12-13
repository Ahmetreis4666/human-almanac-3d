// Generates docs/study_data.json from Dart source data using a string-aware
// balanced-parenthesis parser so the live Web 3D Atlas shares 100% identical
// curated Turkish study notes, Latin glossary, regional presets, clinical cases,
// and 3D quiz bank with the Flutter app.
import fs from 'node:fs';
import path from 'node:path';

const root = process.cwd();
const readUtf8 = (rel) => fs.readFileSync(path.join(root, rel), 'utf8');

function unescapeDart(s) {
  return s
    .replace(/\\'/g, "'")
    .replace(/\\"/g, '"')
    .replace(/\\n/g, '\n')
    .replace(/\\\\/g, '\\');
}

// String-aware balanced parenthesis extractor for Dart constructor invocations
function extractCallBodies(src, ctorName, startFrom = 0) {
  const results = [];
  const rx = new RegExp('(?:^|[^a-zA-Z0-9_])' + ctorName + '\\s*\\(', 'g');
  rx.lastIndex = startFrom;
  let m;
  while ((m = rx.exec(src)) !== null) {
    // Skip class declarations / constructors inside class body (`const Foo({required ...})`)
    const openIdx = rx.lastIndex - 1;
    let depth = 1;
    let i = openIdx + 1;
    let inStr = null;
    while (i < src.length && depth > 0) {
      const ch = src[i];
      if (inStr) {
        if (ch === '\\') { i += 2; continue; }
        if (ch === inStr) inStr = null;
      } else {
        if (ch === "'" || ch === '"') inStr = ch;
        else if (ch === '(') depth++;
        else if (ch === ')') depth--;
      }
      i++;
    }
    const body = src.slice(openIdx + 1, i - 1);
    if (!body.includes('required this.')) {
      results.push({ start: m.index, end: i, body });
    }
    rx.lastIndex = i;
  }
  return results;
}

// Parse top-level named arguments from a constructor body (string-aware)
function parseNamedArgs(body) {
  const args = {};
  let i = 0;
  const len = body.length;

  function skipWsAndComments() {
    while (i < len) {
      if (/\s/.test(body[i])) { i++; continue; }
      if (body[i] === '/' && body[i + 1] === '/') {
        while (i < len && body[i] !== '\n') i++;
        continue;
      }
      break;
    }
  }

  while (i < len) {
    skipWsAndComments();
    if (i >= len) break;
    const keyStart = i;
    while (i < len && /[a-zA-Z0-9_]/.test(body[i])) i++;
    const key = body.slice(keyStart, i);
    skipWsAndComments();
    if (!key || body[i] !== ':') {
      while (i < len && body[i] !== ',') i++;
      i++;
      continue;
    }
    i++; // consume ':'
    skipWsAndComments();

    // Capture value expression until top-level comma or end
    const valStart = i;
    let depthParen = 0, depthBrack = 0, depthBrace = 0;
    let inStr = null;
    while (i < len) {
      const ch = body[i];
      if (inStr) {
        if (ch === '\\') { i += 2; continue; }
        if (ch === inStr) inStr = null;
      } else {
        if (ch === "'" || ch === '"') inStr = ch;
        else if (ch === '(') depthParen++;
        else if (ch === ')') depthParen--;
        else if (ch === '[') depthBrack++;
        else if (ch === ']') depthBrack--;
        else if (ch === '{') depthBrace++;
        else if (ch === '}') depthBrace--;
        else if (ch === ',' && depthParen === 0 && depthBrack === 0 && depthBrace === 0) break;
      }
      i++;
    }
    const rawVal = body.slice(valStart, i).trim();
    if (body[i] === ',') i++;
    args[key] = rawVal;
  }
  return args;
}

function evalDartString(expr) {
  if (!expr) return '';
  const parts = [];
  const rx = /'((?:\\.|[^'\\])*)'|"((?:\\.|[^"\\])*)"/g;
  let m;
  while ((m = rx.exec(expr)) !== null) {
    parts.push(unescapeDart(m[1] ?? m[2] ?? ''));
  }
  return parts.join('');
}

function evalDartList(expr) {
  if (!expr) return [];
  const out = [];
  const rx = /'((?:\\.|[^'\\])*)'|"((?:\\.|[^"\\])*)"|SystemIds\.([a-zA-Z_]+)/g;
  let m;
  while ((m = rx.exec(expr)) !== null) {
    if (m[3]) out.push(m[3]);
    else out.push(unescapeDart(m[1] ?? m[2] ?? ''));
  }
  return out;
}

// 1. Parse curated AnatomyStudyNotes
const studySrc = readUtf8('lib/core/data/anatomy_study_notes.dart');
const curatedStart = studySrc.indexOf('static final Map<String, AnatomyStudyNote> _curated');
const curatedEnd = studySrc.indexOf('static AnatomyStudyNote forStructure', curatedStart);
const curatedSlice = studySrc.slice(curatedStart, curatedEnd);
const curatedNotes = {};
for (const call of extractCallBodies(curatedSlice, 'AnatomyStudyNote')) {
  // Look backwards for the map key `'foo': const`
  const prefix = curatedSlice.slice(Math.max(0, call.start - 90), call.start + 1).trim();
  const km = prefix.match(/'([^']+)'\s*:\s*(?:const)?$/);
  if (!km) continue;
  const a = parseNamedArgs(call.body);
  curatedNotes[km[1]] = {
    summary: evalDartString(a.summaryTr),
    fn: evalDartString(a.functionTr),
    originLabel: evalDartString(a.originLabel),
    origin: evalDartString(a.originValueTr),
    insertionLabel: evalDartString(a.insertionLabel),
    insertion: evalDartString(a.insertionValueTr),
    vascNerve: evalDartString(a.vascularAndNerveTr),
    clinical: evalDartString(a.clinicalNotesTr),
    vesselKind: evalDartString(a.vesselKind) || 'none',
  };
}

// 2. Parse LatinGlossary entries & token table
const glossarySrc = readUtf8('lib/core/data/latin_glossary.dart');
const glossaryEntries = extractCallBodies(glossarySrc, 'LatinGlossaryTerm').map((c) => {
  const a = parseNamedArgs(c.body);
  return {
    term: evalDartString(a.term),
    category: evalDartString(a.category),
    meaning: evalDartString(a.meaningTr),
    exLa: evalDartString(a.exampleLatin),
    exTr: evalDartString(a.exampleTr),
  };
});

const latinTokens = {};
const tokSection = glossarySrc.slice(glossarySrc.indexOf('_tokenTable'));
const tokRx = /'([^']+)'\s*:\s*\('((?:\\.|[^'\\])*)',\s*'((?:\\.|[^'\\])*)'\)/g;
let tm;
while ((tm = tokRx.exec(tokSection)) !== null) {
  latinTokens[tm[1]] = [unescapeDart(tm[2]), unescapeDart(tm[3])];
}

// 3. Parse RegionalPresets, ClinicalCases, QuizBank
const regSrc = readUtf8('lib/core/data/regional_and_clinical_data.dart');

const regions = extractCallBodies(regSrc, 'RegionalPreset').map((c) => {
  const a = parseNamedArgs(c.body);
  return {
    id: evalDartString(a.id),
    titleTr: evalDartString(a.titleTr),
    titleLatin: evalDartString(a.titleLatin),
    subtitleTr: evalDartString(a.subtitleTr),
    systems: evalDartList(a.systems),
    focusMesh: evalDartString(a.focusMesh),
  };
});

const clinicalCases = extractCallBodies(regSrc, 'ClinicalCase').map((c) => {
  const a = parseNamedArgs(c.body);
  return {
    id: evalDartString(a.id),
    titleTr: evalDartString(a.titleTr),
    titleLatin: evalDartString(a.titleLatin),
    specialtyTr: evalDartString(a.specialtyTr),
    summaryTr: evalDartString(a.summaryTr),
    mechanismTr: evalDartString(a.mechanismTr),
    examTipTr: evalDartString(a.examTipTr),
    systems: evalDartList(a.systems),
    focusMesh: evalDartString(a.focusMesh),
    relatedMeshes: evalDartList(a.relatedMeshes),
  };
});

const quizBank = extractCallBodies(regSrc, 'QuizTarget').map((c) => {
  const a = parseNamedArgs(c.body);
  const sysM = (a.systemId || '').match(/SystemIds\.([a-zA-Z_]+)/);
  return {
    meshKey: evalDartString(a.meshKey),
    systemId: sysM ? sysM[1] : 'skeletal',
    hintTr: evalDartString(a.hintTr),
    difficulty: evalDartString(a.difficulty) || 'Temel',
  };
});

const payload = {
  curatedNotes,
  glossaryEntries,
  latinTokens,
  regions,
  clinicalCases,
  quizBank,
};

const outPath = path.join(root, 'docs', 'study_data.json');
fs.writeFileSync(outPath, JSON.stringify(payload), 'utf8');
console.log(
  `Exported docs/study_data.json: ${Object.keys(curatedNotes).length} curated notes, ` +
    `${glossaryEntries.length} glossary entries, ${Object.keys(latinTokens).length} tokens, ` +
    `${regions.length} regions, ${clinicalCases.length} clinical cases, ${quizBank.length} quiz targets ` +
    `(${(fs.statSync(outPath).size / 1024).toFixed(1)} KB)`
);
