import test from 'node:test'
import assert from 'node:assert/strict'
import { existsSync, mkdirSync, mkdtempSync, realpathSync, rmSync, symlinkSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { dirname, join } from 'node:path'
import { checkPaper, destination, releasePlan } from './release.mjs'

function archive(t) {
  const root = mkdtempSync(join(tmpdir(),'release-plan-'))
  t.after(()=>rmSync(root,{recursive:true,force:true}))
  function put(path,content='fixture') {
    mkdirSync(join(root,dirname(path)),{recursive:true})
    writeFileSync(join(root,path),content)
  }
  put('package.json','{}')
  for (const base of ['crease','crease/mixed/demo','crease/lab/demo']) {
    put(base+'/check.mjs')
    put(base+'/export.mjs')
  }
  for (const path of ['mixed/note.tex','mixed/paper.tex','lab/method.tex','lab/check.mjs'])
    put('crease/'+path)
  return {root,put}
}

test('a 009 archive keeps its complete plan and still requires the lab check', t => {
  const {root} = archive(t)
  const plan = releasePlan(root)
  assert.deepEqual(plan.checks,['crease/lab/check.mjs'])
  assert.deepEqual(plan.demos.map(([,name])=>name),['Crease-Lab','Crease-008','Crease-009'])
  assert.deepEqual(plan.papers.map(([,,pages])=>pages),[3,8,8])
  rmSync(join(root,'crease/lab/check.mjs'))
  assert.throws(()=>releasePlan(root),/lacks crease\/lab\/check.mjs/)
})

test('partial frontier exports cannot be mistaken for an old study', t => {
  const {root,put} = archive(t)
  put('crease/frontier/model.ts')
  const files = ['check.mjs','demo/export.mjs','demo/check.mjs','paper.tex']
  for (const path of files) put('crease/frontier/'+path)
  const plan = releasePlan(root)
  assert.deepEqual(plan.checks,['crease/lab/check.mjs','crease/frontier/check.mjs'])
  assert.deepEqual(plan.demos.at(-1),['crease/frontier/demo','Crease-010'])
  assert.deepEqual(plan.papers.at(-1),['crease/frontier/paper.tex','Crease-010',6])
  for (const path of files) {
    const file = 'crease/frontier/'+path
    rmSync(join(root,file))
    assert.throws(()=>releasePlan(root),{message:'Selected archive lacks '+file})
    put(file,'')
    assert.throws(()=>releasePlan(root),{message:'Selected archive lacks '+file})
    put(file)
  }
})

test('a declared frontier script or proof requires the missing study folder', t => {
  const {root,put} = archive(t)
  put('package.json',JSON.stringify({scripts:{audit:'node crease/frontier/check.mjs'}}))
  assert.throws(()=>releasePlan(root),/lacks crease\/frontier\/check.mjs/)
  put('package.json','{}')
  put('crease/proof/Frontier.lean')
  assert.throws(()=>releasePlan(root),/lacks crease\/frontier\/check.mjs/)
})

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

test('a review archive must run all three lab checks and include the interactive challenge',t=>{
  const {root,put}=archive(t)
  const files=['check.mjs','demo/export.mjs','demo/check.mjs','paper.tex']
  for(const f of files) put('crease/frontier/'+f)
  put('crease/proof/Light.lean')
  assert.throws(()=>releasePlan(root),/lacks crease\/review\/check.mjs/)
  for(const f of files) put('crease/review/'+f)
  const plan=releasePlan(root)
  assert.deepEqual(plan.checks,['crease/lab/check.mjs','crease/frontier/check.mjs','crease/review/check.mjs'])
  assert.deepEqual(plan.demos.at(-1),['crease/review/demo','Crease-011'])
  assert.deepEqual(plan.papers.at(-1),['crease/review/paper.tex','Crease-011',6])
  for(const f of files) {
    put('crease/review/'+f,'')
    assert.throws(()=>releasePlan(root),{message:'Selected archive lacks crease/review/'+f})
    put('crease/review/'+f)
  }
})

test('012 archives include their Lean check, browser audit and eight-page paper',t=>{
  const {root,put}=archive(t)
  const files=['check.mjs','demo/export.mjs','demo/check.mjs','paper.tex']
  for(const dir of ['frontier','review','slack']) for(const f of files) put('crease/'+dir+'/'+f)
  assert.throws(()=>releasePlan(root),/lacks crease\/proof\/check-slack.mjs/)
  put('crease/proof/check-slack.mjs')
  const plan=releasePlan(root)
  assert.deepEqual(plan.checks.slice(-2),['crease/slack/check.mjs','crease/proof/check-slack.mjs'])
  assert.deepEqual(plan.demos.at(-1),['crease/slack/demo','Crease-012'])
  assert.deepEqual(plan.papers.at(-1),['crease/slack/paper.tex','Crease-012',8])
  for(const f of files){
    put('crease/slack/'+f,'')
    assert.throws(()=>releasePlan(root),{message:'Selected archive lacks crease/slack/'+f})
    put('crease/slack/'+f)
  }
})
