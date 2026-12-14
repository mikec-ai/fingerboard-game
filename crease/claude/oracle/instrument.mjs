// Build loop-counting copies of Codex's solver sources under ./instrumented/.
// Every loop body and every function body gets `globalThis.__c.n++` prepended,
// so __c.n after a call is the number of loop iterations plus function calls:
// a machine-independent work measure. Sources are never modified in place.
// Needs a parser: rolldown/parseAst from the repository's node_modules.
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const crease = path.resolve(here, '../..');
const FILES = ['lab/sparse.mjs', 'lab/dyadic.mjs', 'lab/light.mjs', 'lab/persistent.mjs', 'lab/assigned.mjs', 'lab/limits.mjs', 'lab/cuts.mjs', 'lab/windows.mjs', 'lab/quadratic.mjs',
  'strip/interval.ts', 'strip/program.ts', 'mixed/model.ts', 'mixed/linear.ts', 'mixed/ordinal.ts', 'mixed/partition.ts', 'mixed/assignments.ts', 'mixed/repair.ts',
  'frontier/mixed.mjs', 'frontier/rank.mjs', 'frontier/rmq.mjs', 'review/scan.mjs', 'review/mixed.mjs', 'review/explore/span.mjs'];

async function loadParser() {
  for (const base of [path.resolve(crease, '..'), process.cwd()]) {
    try { const req = createRequire(path.join(base, 'x.js')); return (await import(req.resolve('rolldown/parseAst'))).parseAst; } catch { /* next */ }
  }
  return null;
}

export async function build() {
  const parseAst = await loadParser();
  if (!parseAst) return null;
  const { stripTypeScriptTypes } = await import('node:module');
  const out = path.join(here, 'instrumented');
  const tick = 'globalThis.__c.n++;';
  const LOOPS = new Set(['ForStatement', 'WhileStatement', 'ForOfStatement', 'ForInStatement', 'DoWhileStatement']);
  const FUNCS = new Set(['FunctionDeclaration', 'FunctionExpression', 'ArrowFunctionExpression']);
  for (const f of FILES) {
    let src = fs.readFileSync(path.join(crease, f), 'utf8');
    if (f.endsWith('.ts')) src = stripTypeScriptTypes(src); // blanks out types, keeps offsets
    const ast = parseAst(src);
    const edits = [];
    const bodyOf = (stmt) => {
      if (stmt.type === 'BlockStatement') edits.push([stmt.start + 1, tick]);
      else { edits.push([stmt.start, '{' + tick]); edits.push([stmt.end, '}']); }
    };
    const visit = (node) => {
      if (!node || typeof node !== 'object') return;
      if (Array.isArray(node)) { node.forEach(visit); return; }
      if (typeof node.type === 'string') {
        if (LOOPS.has(node.type)) bodyOf(node.body);
        else if (FUNCS.has(node.type) && node.body?.type === 'BlockStatement') edits.push([node.body.start + 1, tick]);
      }
      for (const k in node) if (k !== 'type' && k !== 'start' && k !== 'end') visit(node[k]);
    };
    visit(ast);
    edits.sort((a, b) => b[0] - a[0] || (a[1] === '}' ? 1 : -1));
    let text = src;
    for (const [pos, ins] of edits) text = text.slice(0, pos) + ins + text.slice(pos);
    const dst = path.join(out, f);
    fs.mkdirSync(path.dirname(dst), { recursive: true });
    fs.writeFileSync(dst, text);
  }
  return out;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) console.log((await build()) ?? 'parser (rolldown/parseAst) not found');
