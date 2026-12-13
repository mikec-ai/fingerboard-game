type Cue = 'roll' | 'capture' | 'pick' | 'snap' | 'rotate' | 'release' | 'bell' | 'miss';

const lengths: Record<Cue, number> = {
  roll: 1.1, capture: 1.2, pick: 0.2, snap: 0.32, rotate: 0.25,
  release: 0.55, bell: 3.1, miss: 0.55,
};

// Render each sound once. A cue needs only one playback node even when
// several resonances and delayed impacts overlap.
function synthesize(context: AudioContext, cue: Cue) {
  const rate = context.sampleRate;
  const buffer = context.createBuffer(1, Math.ceil(rate * lengths[cue]), rate);
  const samples = buffer.getChannelData(0);

  function mode(start: number, hz: number, volume: number, decay: number, attack = 0.001) {
    const offset = Math.round(start * rate);
    const length = Math.min(samples.length - offset, Math.ceil((attack + 7 * decay) * rate));
    const attenuation = Math.exp(-1 / (rate * decay));
    const radians = 2 * Math.PI * hz / rate;
    let amplitude = volume;
    for (let i = 0; i < length; i++) {
      samples[offset + i] += Math.sin(i * radians) * amplitude * Math.min(1, i / (rate * attack));
      amplitude *= attenuation;
    }
  }

  function tap(start: number, hz: number, volume: number) {
    mode(start, hz, volume, 0.021);
    mode(start, hz * 2.64, volume * 0.42, 0.009);
    mode(start, 3310, volume * 0.24, 0.004);
  }

  switch (cue) {
    case 'roll': {
      // Surface texture excites two rail resonances. The pulses get closer
      // together as the ball accelerates down the ramp.
      let low = 0;
      let high = 0;
      const slow = 1 - Math.exp(-2 * Math.PI * 200 / rate);
      const fast = 1 - Math.exp(-2 * Math.PI * 1400 / rate);
      for (let i = 0; i < samples.length; i++) {
        const t = i / rate;
        const grain = Math.random() * 2 - 1;
        low += slow * (grain - low);
        high += fast * (grain - high);
        const pulse = 0.73 + 0.27 * Math.sin(2 * Math.PI * (4 * t + 10 * t * t));
        const envelope = Math.min(1, t * 20, (buffer.duration - t) * 16);
        samples[i] = (high - low) * pulse * (0.045 + 0.23 * t) * envelope;
      }
      tap(0, 560, 0.08);
      for (let i = 1; i <= 14; i++) {
        const time = Math.sqrt(i / 15);
        mode(time, 412, 0.024 * time, 0.025);
        mode(time, 1183, 0.011 * time, 0.011);
      }
      break;
    }
    case 'capture':
      tap(0, 245, 0.25);
      mode(0, 523.25, 0.19, 0.19, 0.009);
      mode(0.035, 784, 0.12, 0.22, 0.03);
      mode(0.075, 1046.5, 0.08, 0.18, 0.04);
      break;
    case 'pick':
      tap(0, 715, 0.12);
      mode(0.014, 1046.5, 0.045, 0.03);
      break;
    case 'snap':
      tap(0, 315, 0.23);
      tap(0.021, 764, 0.09);
      mode(0, 1568, 0.05, 0.05);
      break;
    case 'rotate':
      tap(0, 860, 0.09);
      tap(0.032, 637, 0.13);
      break;
    case 'release':
      mode(0, 1046.5, 0.098, 0.07);
      mode(0.018, 523.25, 0.17, 0.09);
      tap(0.008, 358, 0.21);
      break;
    case 'bell':
      // Two closely spaced modes make the brass dome beat as it rings.
      tap(0, 390, 0.16);
      mode(0, 1046.5, 0.24, 0.53);
      mode(0, 1049.2, 0.11, 0.42);
      mode(0, 2119, 0.085, 0.24);
      mode(0, 3067, 0.054, 0.13);
      mode(0, 4812, 0.028, 0.044);
      break;
    case 'miss':
      tap(0, 245, 0.18);
      tap(0.14, 218, 0.085);
      tap(0.23, 205, 0.035);
      break;
  }
  return buffer;
}

export function createMachineAudio() {
  let context: AudioContext | undefined;
  let enabled = true;
  const sounds = new Map<Cue, AudioBuffer>();
  const playing = new Map<Cue, { source: AudioBufferSourceNode; gain: GainNode }>();

  function unlock() {
    if (!enabled || typeof AudioContext === 'undefined') return;
    try {
      context ??= new AudioContext({ latencyHint: 'interactive' });
      if (context.state !== 'running') void context.resume().catch(() => {});
    } catch {
      // The game can run silently when a browser refuses an audio context.
      context = undefined;
    }
  }

  function stop(cue: Cue) {
    const voice = playing.get(cue);
    if (!voice || !context) return;
    playing.delete(cue);
    const now = context.currentTime;
    voice.gain.gain.setTargetAtTime(0, now, 0.004);
    voice.source.stop(now + 0.025);
  }

  function reset() {
    for (const cue of playing.keys()) stop(cue);
  }

  function setEnabled(next: boolean) {
    enabled = next;
    if (enabled) unlock();
    else reset();
  }

  function play(cue: Cue) {
    if (!enabled || !context || context.state === 'closed') return;
    if (cue === 'capture') stop('roll');
    if (cue === 'release') stop('capture');
    stop(cue);
    const source = context.createBufferSource();
    const gain = context.createGain();
    const buffer = sounds.get(cue) ?? synthesize(context, cue);
    sounds.set(cue, buffer);
    source.buffer = buffer;
    source.connect(gain).connect(context.destination);
    playing.set(cue, { source, gain });
    source.onended = () => {
      if (playing.get(cue)?.source === source) playing.delete(cue);
      source.disconnect();
      gain.disconnect();
    };
    source.start();
  }

  return { unlock, setEnabled, play, reset };
}
