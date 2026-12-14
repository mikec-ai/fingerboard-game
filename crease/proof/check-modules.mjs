import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { mkdtempSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'

// Build in dependency order without trusting any stale local .olean files.
// Treat both warnings and unexpected proof dependencies as failures.
export function fixtures(modules, main) {
  const cwd = fileURLToPath(new URL('.', import.meta.url))
  const dir = mkdtempSync(join(tmpdir(), 'crease-lean-'))
  function lean(...args) {
    const result = execFileSync(process.env.LEAN ?? 'lean', args, {
      cwd, env: { ...process.env, LEAN_PATH: dir }, encoding: 'utf8', maxBuffer: 4*1024*1024,
    }).trim()
    return result ? result.split(/\r?\n/) : []
  }
  try {
    for (const [name, expected] of Object.entries(modules)) {
      const lines = lean('-o',join(dir,name+'.olean'),name+'.lean')
      for (const theorem of expected) {
        const line = lines.shift()
        assert.ok(line?.startsWith("'Crease."+theorem+"' "), String(line))
        assert.match(line, / (does not depend on any axioms|depends on axioms: \[propext, (Classical.choice, )?Quot.sound\])$/)
        console.log(line)
      }
      assert.deepEqual(lines, [])
    }
    return lean('--run',main+'.lean')
  } finally {
    rmSync(dir, { recursive:true, force:true })
  }
}
