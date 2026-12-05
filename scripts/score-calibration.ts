import { readFileSync } from 'node:fs';
import { dirname } from 'node:path';
import { reportCalibration } from './calibration-report.ts';
import { TUNE_ID, TUNE_VERSIONS } from '../src/simulation.ts';

const [path, requestedTune = TUNE_ID, ...extra] = process.argv.slice(2);
const tune = TUNE_VERSIONS.find(version => version === requestedTune);
if (!path || !tune || extra.length) {
  console.error('Usage: npm run physics:score -- path/to/corpus.json [physics-tune]');
  process.exit(2);
}

console.log(JSON.stringify(reportCalibration(readFileSync(path, 'utf8'), dirname(path), tune), null, 2));
