import { readFileSync } from 'node:fs';
import { isDeepStrictEqual } from 'node:util';
import { parseTrace, simulateTrace } from './replay-trace.ts';

const path = process.argv[2];
if (!path) {
  console.error('Usage: npm run replay -- path/to/attempt.json');
  process.exit(2);
}

const trace = parseTrace(readFileSync(path, 'utf8'));
const { version, events, snapshot, attempts, strikes, popDiagnostics } = simulateTrace(trace);
// Older traces did not include wheel-contact estimates. Compare the fields
// those traces recorded while printing the complete measurements.
const comparable = events.map((event, index) => {
  if (event.type !== 'land' || !trace.events[index] || Object.hasOwn(trace.events[index], 'wheels')) return event;
  const { wheels: _wheels, ...legacy } = event;
  return legacy;
});
const match = isDeepStrictEqual(JSON.parse(JSON.stringify(comparable)), trace.events);
console.log(JSON.stringify({
  build: trace.build,
  recordedTune: trace.tune,
  localTune: version,
  match,
  snapshot,
  strikes,
  popDiagnostics,
  attempts,
  events,
}, null, 2));
if (!match) process.exitCode = 1;
