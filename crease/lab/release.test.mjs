import test from 'node:test'
import assert from 'node:assert/strict'
import { existsSync, mkdirSync, mkdtempSync, realpathSync, rmSync, symlinkSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { checkPaper, destination } from './release.mjs'

test('a release needs its own fresh directory outside the checkout', t => {
  const root = realpathSync(mkdtempSync(join(tmpdir(), 'release-')))
  t.after(() => rmSync(root,{recursive:true,force:true}))
  const repo = join(root,'repo'), alias = join(root,'alias')
  mkdirSync(repo)
  symlinkSync(repo,alias)
  for (const unsafe of [undefined,repo,join(repo,'new'),join(alias,'new')])
    assert.throws(() => destination(repo,unsafe))
  assert.ok(!existsSync(join(repo,'new')))
  const out = join(root,'repo-release')
  assert.equal(destination(repo,out),out)
  assert.throws(() => destination(repo,out), {code:'EEXIST'})
})

test('final TeX page counts and typography diagnostics gate release', () => {
  const info = 'Title: Study\nPages:       8\n'
  for (const line of ['LaTeX Warning: unresolved', 'pdfTeX warning (ext4): ignored', 'Overfull \\hbox', 'Overfull \\vbox',
    'Missing character: absent glyph', '! Undefined control sequence'])
    assert.throws(() => checkPaper(line,info,8))
  assert.throws(() => checkPaper('',info,7))
  assert.throws(() => checkPaper('','',8))
  assert.deepEqual(checkPaper('Underfull \\hbox',info,8), {pages:8,underfull:['Underfull \\hbox']})
})
