import { readFileSync } from 'node:fs';
import { isDeepStrictEqual } from 'node:util';
import type { BoardSnapshot } from '../src/contracts.ts';
import { TUNE_ID, TUNE_VERSIONS } from '../src/simulation.ts';
import { parseTrace, simulateTrace } from './replay-trace.ts';

const [path, before = 'bench-10', after = TUNE_ID] = process.argv.slice(2);
const beforeTune = TUNE_VERSIONS.find(version => version === before);
const afterTune = TUNE_VERSIONS.find(version => version === after);
if (!path || !beforeTune || !afterTune || beforeTune === afterTune || process.argv.length > 5) {
  console.error('Usage: npm run --silent physics:compare -- trace.json [before-tune after-tune]');
  console.error(`Choose two distinct tunes from ${TUNE_VERSIONS.join(', ')}.`);
  process.exit(2);
}

const trace = parseTrace(readFileSync(path, 'utf8'));
const referencePoses: Readonly<BoardSnapshot>[] = [];
const reference = simulateTrace(trace, beforeTune, pose => referencePoses.push(pose));
let firstChangedPose: { reference: Readonly<BoardSnapshot>; candidate: Readonly<BoardSnapshot> } | null = null;
const candidate = simulateTrace(trace, afterTune, pose => {
  const baseline = referencePoses[pose.tick - 1];
  if (!firstChangedPose && !isDeepStrictEqual(baseline, pose)) {
    firstChangedPose = { reference: baseline, candidate: pose };
  }
});
let firstChangedEvents = null;
for (let index = 0; index < Math.max(reference.events.length, candidate.events.length); index++) {
  const previous = reference.events[index] ?? null;
  const next = candidate.events[index] ?? null;
  if (isDeepStrictEqual(previous, next)) continue;
  const tick = Math.min(previous?.tick ?? Infinity, next?.tick ?? Infinity);
  firstChangedEvents = {
    tick,
    reference: reference.events.filter(event => event.tick === tick),
    candidate: candidate.events.filter(event => event.tick === tick),
  };
  break;
}

console.log(JSON.stringify({
  build: trace.build,
  recordedTune: trace.tune,
  stance: trace.setup.stance,
  switch: trace.setup.switch,
  tickCount: trace.inputs.length,
  frameTiming: trace.frameTiming,
  speedChanges: trace.speedChanges,
  firstChangedPose,
  firstChangedEvents,
  reference,
  candidate,
}, null, 2));
