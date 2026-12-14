// One record per reviewed technique. The join keys mean that two methods
// perform a comparable task, never that they solve the same problem.
// Source IDs resolve to evidence notes in the Superbee bundle.
const sources = [
  // evidence note, approach, shared tasks, state, operation, result
  ['code/formats','FOLD projection','geometry','mesh','reflect faces','coordinates'],
  ['code/formats','Rabbit Ear','geometry replay','mesh','split and transform','coordinates'],
  ['code/simulation','OrigamiSimulator','geometry motion','mesh','integrate forces','pose'],
  ['code/simulation','rigidori-animation','motion','angles','evaluate formula','pose'],
  ['code/simulation','rigid-origami','design','mesh','extend pattern','shape score'],
  ['code/algorithms','Map folding count','packet stack','ordered stacks','reflect packet','count arrangements'],
  ['code/algorithms','origami-lab','optimize design','rational marks','construct line','shortest construction'],
  ['code/algorithms','Beloch','replay stack','ordered stacks','execute command','frames'],
  ['code/algorithms','DeepMind checker','stack geometry','face ranks','check constraints','final validity'],
  ['code/verification','VAL','replay check','actions','execute command','goal reached'],
  ['code/verification','LRAT','check','clauses','derive clauses','contradiction'],
  ['code/verification','BenchExec','check','run log','classify','termination status'],
  ['papers/simple','Arkin §8','packet optimize','interval','reflect packet','shortest sequence'],
  ['papers/simple','Akitaya 2020','packet prefix','interval','reflect packet','feasibility'],
  ['papers/simple','Akitaya 2023 mixed','packet','induced signs','reflect packet','feasibility'],
  ['papers/related','Hu §3','prefix optimize','interval','align cut marks','shortest sequence'],
  ['papers/precrease','Cardinal','packet optimize','marks and geometry','fold and reset','minimum precreasing'],
  ['papers/physical','Demaine thickness','stack optimize','ordered stacks','assign levels','crease width'],
  ['papers/physical','Ku and Demaine','geometry design','offset facets','widen hinges','flat clearance'],
  ['papers/strings','Dumitran §3.3','prefix optimize','interval','copy square','shortest sequence'],
  ['papers/strings','Boneh et al.','prefix optimize','interval','delete opposite arm','shortest sequence'],
  ['papers/spacing','Three Squares','prefix','prefix lengths','compare copies','spacing'],
  ['papers/spacing','Anti-palindromic compositions','prefix','parts','compare mirrored parts','count compositions'],
  ['foundation','Crease A1','packet optimize prefix','interval','reflect packet','shortest sequence'],
  ['foundation','Crease load experiment','packet optimize','signed loads','reflect packet','shortest sequence']
]
const axes = ['state','operation','result']
const questions = {
  state: 'Can two histories merged by the smaller state have different futures?',
  operation: 'Does replacing the move preserve the viable successors and costs?',
  result: 'Does an optimum or certificate for one goal settle the other?'
}
const rows = sources.map(([note,name,tasks,...features]) => ({note,name,tasks:tasks.split(' '),features}))
const pairs = []
for (const [i,a] of rows.entries()) {
  for (const b of rows.slice(i+1)) {
    const common = a.tasks.filter(t => b.tasks.includes(t))
    if (!common.length) continue
    const delta = axes.filter((_,j) => a.features[j] !== b.features[j])
    pairs.push({ a:a.name, b:b.name, common, delta })
  }
}
if (process.argv.includes('--json')) {
  console.log(JSON.stringify({ rows, pairs }, null, 2))
} else {
  const close = pairs.filter(p => p.delta.length <= 1)
  console.log(`# Where methods disagree

[Research atlas](atlas.md)

This is a screening tool. We manually encode a technique from each source, join pairs sharing at least one task and compare state, operation and result. The source link carries the precise assumptions. Run \`node crease/research/compare.mjs --json\` for all matched pairs. A single difference suggests an experiment. Even identical labels can hide different move semantics.

Of ${rows.length} entries and ${rows.length*(rows.length-1)/2} possible pairs, ${pairs.length} have a common task. The ${close.length} closest pairs below differ on at most one axis.

| Pair | Difference | What to test |
| --- | --- | --- |`)
  for (const {a,b,delta} of close)
    console.log(`| ${a} × ${b} | ${delta[0] ?? 'None recorded'} | ${questions[delta[0]] ?? 'Check exact domains and prior art before attributing any improvement.'} |`)
  console.log(`
## Evidence and assumptions

| Approach | Tasks | State | Operation | Result |
| --- | --- | --- | --- | --- |`)
  for (const r of rows)
    console.log(`| [${r.name}](${r.note}.md) | ${r.tasks.join(', ')} | ${r.features.join(' | ')} |`)
}
