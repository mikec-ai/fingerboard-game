import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { createReadStream } from 'node:fs';
import { mkdir, mkdtemp, readdir, stat, writeFile } from 'node:fs/promises';
import { basename, join, resolve } from 'node:path';

interface VideoProbe {
  streams: {
    codec_name: string;
    width: number;
    height: number;
    avg_frame_rate: string;
    time_base: string;
  }[];
  frames: { best_effort_timestamp?: number }[];
}

const [filename, from, to, output] = process.argv.slice(2);
if (process.argv.length < 5 || process.argv.length > 6 || !/^\d+$/.test(from) || !/^\d+$/.test(to)) {
  console.error('Usage: npm run --silent physics:frames -- original-video first-frame last-frame [output-directory]');
  process.exit(2);
}

const input = resolve(filename);
const first = Number(from);
const last = Number(to);
assert(Number.isSafeInteger(first) && Number.isSafeInteger(last) && last >= first,
  'Supply a zero-based frame range with the last frame at or after the first frame.');
assert((await stat(input)).isFile(), 'The source video must be a local file.');

const probe = JSON.parse(execFileSync('ffprobe', [
  '-v', 'error', '-select_streams', 'v:0',
  '-show_entries', 'stream=codec_name,width,height,avg_frame_rate,time_base:frame=best_effort_timestamp',
  '-of', 'json', input,
], { encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 })) as VideoProbe;

const [stream] = probe.streams ?? [];
assert(stream && probe.frames?.length, 'The source has no decoded video frames.');
assert(last < probe.frames.length, `Last available frame is ${probe.frames.length - 1}.`);
const [tickNumerator, tickDenominator] = stream.time_base.split('/').map(Number);
assert(tickNumerator > 0 && tickDenominator > 0, 'The video stream has an invalid playback timebase.');
const tickMs = tickNumerator * 1000 / tickDenominator;
const frames = probe.frames.slice(first, last + 1).map((frame, index) => {
  const pts = frame.best_effort_timestamp;
  assert(typeof pts === 'number' && Number.isSafeInteger(pts), `Frame ${first + index} has no usable timestamp.`);
  return { frame: first + index, pts, playbackMs: pts * tickMs };
});

const cadence = new Set<number>();
for (let index = 1; index < frames.length; index++) {
  cadence.add(frames[index].pts - frames[index - 1].pts);
}
const sourceDigest = createHash('sha256');
for await (const chunk of createReadStream(input)) sourceDigest.update(chunk);

let sheets: { directory: string; files: string[] } | undefined;
if (output) {
  const parent = resolve(output);
  await mkdir(parent, { recursive: true });
  const directory = await mkdtemp(join(parent, `frames-${first}-${last}-`));
  const perSheet = 24;
  const layout = [
    `select='between(n,${first},${last})'`,
    'scale=384:256:force_original_aspect_ratio=decrease',
    'pad=384:256:(ow-iw)/2:(oh-ih)/2',
    `drawtext=text='%{eif\\:n+${first}\\:d}  %{pts\\:hms}':fontcolor=white:fontsize=14:box=1:boxcolor=black:x=6:y=6`,
    `tile=4x6:nb_frames=${perSheet}:margin=2:padding=2`,
  ].join(',');
  const count = Math.ceil(frames.length / perSheet);
  execFileSync('ffmpeg', [
    '-hide_banner', '-loglevel', 'error', '-copyts', '-i', input,
    '-map', '0:v:0', '-vf', layout, '-fps_mode', 'passthrough',
    '-frames:v', String(count), '-q:v', '2', 'sheet-%04d.jpg',
  ], { cwd: directory });
  const files = (await readdir(directory)).filter(file => file.startsWith('sheet-')).sort();
  assert.equal(files.length, count, 'FFmpeg did not write every requested contact sheet.');
  sheets = { directory, files };
}

const report = {
  filename: basename(input),
  sha256: sourceDigest.digest('hex'),
  codec: stream.codec_name,
  size: { width: stream.width, height: stream.height },
  totalFrames: probe.frames.length,
  playbackTimebase: stream.time_base,
  containerAverageFrameRate: stream.avg_frame_rate,
  playbackFrameStepsMs: [...cadence].sort((a, b) => a - b).map(ticks => ticks * tickMs),
  frames,
  sheets,
};
const serialized = JSON.stringify(report, null, 2);
if (sheets) await writeFile(join(sheets.directory, 'timestamps.json'), serialized + '\n');
console.log(serialized);
