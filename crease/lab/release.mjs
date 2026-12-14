// Node 24, Linux. Run from the repository root with a trusted source revision.
// LEAN=/absolute/path/to/lean node crease/lab/release.mjs --out /tmp/Crease-012 [--commit HEAD]
// The output parent must exist. Each attempt gets a new directory, even on failure.
import { execFileSync, spawnSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { appendFileSync, copyFileSync, lstatSync, mkdirSync, mkdtempSync, readFileSync,
  readdirSync, realpathSync, rmSync, writeFileSync } from 'node:fs'
import { basename, dirname, join, resolve, sep } from 'node:path'
import { parseArgs } from 'node:util'

const sha = path => createHash('sha256').update(readFileSync(path)).digest('hex')

export function checkPaper(log, info, pages) {
  const count = Number(info.match(/^Pages:\s+(\d+)/m)?.[1])
  if (count !== pages) throw Error(`Expected ${pages} pages, got ${count}`)
  const problem = log.split('\n').find(line => /(?:^|\s)warning(?:\s|:)|^!|Overfull \\[hv]box|Missing character:/i.test(line))
  if (problem) throw Error('Final TeX pass failed review. ' + problem)
  return { pages, underfull: log.match(/^Underfull .*$/gm) ?? [] }
}

export function destination(repo, requested) {
  if (!requested) throw Error('Provide --out with a new directory outside the repository')
  const path = resolve(requested)
  const out = join(realpathSync(dirname(path)), basename(path))
  if (out === repo || out.startsWith(repo + sep)) throw Error('Output must be outside the repository')
  mkdirSync(out)
  return out
}

// Inspect the extracted revision, never the checkout running this driver.
// A partially packed study must fail before installation or script execution.
export function releasePlan(cwd) {
  const entry = path => lstatSync(join(cwd,path),{throwIfNoEntry:false})
  const scripts = JSON.parse(readFileSync(join(cwd,'package.json'),'utf8')).scripts ?? {}
  const checks = ['crease/lab/check.mjs']
  const demos = [['crease','Crease-Lab'],['crease/mixed/demo','Crease-008'],['crease/lab/demo','Crease-009']]
  const papers = [['crease/mixed/note.tex','Crease-007',3],['crease/mixed/paper.tex','Crease-008',8],
    ['crease/lab/method.tex','Crease-009',8]]
  const slack = entry('crease/slack') || entry('crease/proof/Slack.lean') ||
    Object.values(scripts).some(cmd=>cmd.includes('crease/slack/'))
  const review = slack || entry('crease/review') || entry('crease/proof/Light.lean') ||
    Object.values(scripts).some(cmd=>cmd.includes('crease/review/'))
  if (review || entry('crease/frontier') || entry('crease/proof/Frontier.lean') ||
      Object.values(scripts).some(cmd=>cmd.includes('crease/frontier/'))) {
    checks.push('crease/frontier/check.mjs')
    demos.push(['crease/frontier/demo','Crease-010'])
    papers.push(['crease/frontier/paper.tex','Crease-010',6])
  }
  if (review) {
    checks.push('crease/review/check.mjs')
    demos.push(['crease/review/demo','Crease-011'])
    papers.push(['crease/review/paper.tex','Crease-011',6])
  }
  if (slack) {
    checks.push('crease/slack/check.mjs','crease/proof/check-slack.mjs')
    demos.push(['crease/slack/demo','Crease-012'])
    papers.push(['crease/slack/paper.tex','Crease-012',8])
  }
  const required = [...checks,...demos.flatMap(([base])=>[base+'/export.mjs',base+'/check.mjs']),
    ...papers.map(([path])=>path)]
  for (const path of required) {
    const file = entry(path)
    if (!file?.isFile() || !file.size) throw Error('Selected archive lacks ' + path)
  }
  return {checks,demos,papers}
}

function release() {
  const { values } = parseArgs({options:{
    commit:{type:'string',default:'HEAD'}, out:{type:'string'},
  }})
  const git = (...args) => execFileSync('git', args, { encoding:'utf8' }).trim()
  const repo = realpathSync(git('rev-parse','--show-toplevel'))
  process.chdir(repo)
  const commit = git('rev-parse','--verify','--end-of-options',values.commit+'^{commit}')
  const out = destination(repo,values.out)
  const work = mkdtempSync(join(out,'.scratch-'))
  const cwd = join(work,'Crease')
  const env = { ...process.env, TMPDIR:work, LC_ALL:'C', SOURCE_DATE_EPOCH:git('show','-s','--format=%ct',commit) }
  const report = {commit, driver:sha(new URL(import.meta.url)), node:process.version,
    checks:[], papers:{}, status:'failed'}
  const log = join(out,'release.log')
  function run(cmd, args, dir = cwd) {
    const label = [cmd,...args].join(' ')
    console.log(label)
    const t = Date.now()
    const r = spawnSync(cmd,args,{cwd:dir, env, encoding:'utf8', maxBuffer:64*1024*1024})
    const output = (r.stdout || '') + (r.stderr || '')
    appendFileSync(log, '\n$ ' + label + '\n' + output + '\n')
    const step = {label, milliseconds:Date.now()-t, status:r.status}
    report.checks.push(step)
    if (r.error) throw r.error
    if (r.status !== 0) {
      if (cmd === 'npm' && args.includes('--offline') && output.includes('ENOTCACHED')) {
        step.retry = 'Dependency missing from local cache'
        return run('npm',args.filter(arg => arg !== '--offline'))
      }
      throw Error(`${label} failed (${r.signal ?? r.status}). See ${log}\n${output.slice(-900)}`)
    }
    return r.stdout
  }
  const node = (...args) => run(process.execPath,args)
  try {
    const zip = join(out,'Crease-source.zip')
    run('git',['archive','--format=zip','--prefix=Crease/','--output='+zip,commit,'--',
      'crease','package.json','package-lock.json','tsconfig.json'],repo)
    run('unzip',['-q',zip,'-d',work],work)
    const plan = releasePlan(cwd)
    report.plan = plan
    run('npm',['ci','--no-audit','--no-fund','--offline'])
    run('npm',['run','test:crease'])
    run('npm',['run','test:crease:lean'])
    node('crease/mixed/reproduction/run.mjs','--lean')
    for (const check of plan.checks) node(check)

    for (const [base,name] of plan.demos) {
      const html = join(out,name+'.html')
      node(base+'/export.mjs',html)
      node(base+'/check.mjs',html,...(name==='Crease-010' ? ['--full'] : []))
    }
    for (const [source,name,pages] of plan.papers) {
      // Several studies use paper.tex. Never share .aux or .pdf files.
      const dir = join(work,name)
      mkdirSync(dir)
      const base = join(dir,basename(source,'.tex'))
      for (let pass=1; pass<=2; pass++)
        run('pdflatex',['-halt-on-error','-interaction=nonstopmode','-output-directory='+dir,source])
      const pdf = base+'.pdf'
      const texLog = readFileSync(base+'.log','utf8')
      report.papers[name] = checkPaper(texLog,run('pdfinfo',[pdf]),pages)
      copyFileSync(pdf,join(out,name+'.pdf'))
    }
    report.status = 'passed'
  } catch (error) {
    report.error = error.message
    throw error
  } finally {
    rmSync(work,{recursive:true,force:true})
    writeFileSync(join(out,'report.json'),JSON.stringify(report,null,2)+'\n')
  }
  const sums = readdirSync(out).sort().map(f => sha(join(out,f))+'  '+f+'\n').join('')
  writeFileSync(join(out,'SHA256SUMS'),sums)
  console.log('Release passed', commit, out)
}
if (import.meta.main) release()
