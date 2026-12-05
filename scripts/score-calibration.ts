import { readFileSync } from 'node:fs';
import { dirname } from 'node:path';
import { reportCalibration } from './calibration-report.ts';

const path = process.argv[2];
if (!path) {
  console.error('Usage: npm run physics:score -- path/to/corpus.json');
  process.exit(2);
}

console.log(JSON.stringify(reportCalibration(readFileSync(path, 'utf8'), dirname(path)), null, 2));
