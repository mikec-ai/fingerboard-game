import { bellBeat } from './mechanism/beat.ts';

// Bake the four little instruments once, on the first sound gesture.
// Using a short sample bank keeps synthesis and decoding out of the frame loop.
function instruments(ctx: AudioContext) {
  const rate = 22050;
  const wave = (cycles: number) => Math.sin(2 * Math.PI * cycles);
  function sample(seconds: number, voice: (t: number) => number) {
    const buffer = ctx.createBuffer(1, Math.ceil(seconds * rate), rate);
    const data = buffer.getChannelData(0);
    for (let i = 0; i < data.length; i++) {
      const t = i / rate;
      data[i] = voice(t) * Math.min(1, (seconds - t) * 100);
    }
    return buffer;
  }

  // The escapement clicks twice, first the pallet, then the case ringing.
  const tick = sample(0.065, (t) => {
    const click = (Math.random() - 0.5) * Math.exp(-530 * t);
    const caseTime = Math.max(0, t - 0.009);
    return (
      click +
      wave(t * 1940) * 0.4 * Math.exp(-260 * t) +
      (wave(caseTime * 870) + 0.4 * wave(caseTime * 2625)) * 0.24 * Math.exp(-93 * caseTime)
    );
  });

  const bird = sample(0.215, (t) => {
    // A rising whistle that curls down at the tip.
    const phase = 1260 * t + 5800 * t ** 2 - 16900 * t ** 3 + 0.32 * wave(t * 17);
    return (wave(phase) + 0.11 * wave(phase * 2)) * wave(t / 0.43) ** 2;
  });
  const cricket = sample(0.2, (t) => {
    const pulse = (t % 0.04) / 0.04;
    return wave(t * 3620 + 0.23 * wave(t * 25)) * wave(pulse / 2) ** 4 * wave(t / 0.4);
  });

  // A quiet hum tone below the strike, a slightly detuned pair and
  // inharmonic bronze overtones that die out first. Echoes are baked in.
  const bell = sample(3, (t) => {
    const p = 392 * t;
    return (
      (1 - Math.exp(-160 * t)) *
      ((wave(p) * 0.46 + wave(p * 1.003) * 0.23 + wave(p / 2) * 0.21) * Math.exp(-1.75 * t) +
        (wave(p * 1.194) * 0.12 + wave(p * 2.01) * 0.13) * Math.exp(-3.8 * t) +
        wave(p * 2.73) * 0.11 * Math.exp(-8 * t))
    );
  });
  const tail = bell.getChannelData(0);
  for (const delay of [0.128, 0.317]) {
    const offset = Math.round(rate * delay);
    for (let i = offset; i < tail.length; i++) tail[i] += tail[i - offset] * 0.18;
  }
  return { tick, bird, cricket, bell };
}

function movement(ctx: AudioContext) {
  const sounds = instruments(ctx);
  const output = ctx.createGain();
  output.connect(ctx.destination);
  const notes = new Set<AudioBufferSourceNode>();

  function play(buffer: AudioBuffer, at: number, pitch: number, volume: number, pan = 0) {
    const source = ctx.createBufferSource();
    source.buffer = buffer;
    source.playbackRate.value = pitch;
    const gain = ctx.createGain();
    gain.gain.value = volume;
    source.connect(gain);
    if (pan && ctx.createStereoPanner) {
      const balance = ctx.createStereoPanner();
      balance.pan.value = pan;
      gain.connect(balance).connect(output);
    } else gain.connect(output);
    notes.add(source);
    source.onended = () => notes.delete(source);
    source.start(at);
  }

  let previous: number | undefined;
  let nextTick = 0,
    nextCall = 0,
    nextBell = 0;
  let tick = false;
  let lastBeat = 0;
  let beatMinutes = 0;

  function hush() {
    if (previous === undefined) return;
    previous = undefined;
    output.gain.setTargetAtTime(0, ctx.currentTime, 0.008);
    for (const note of notes) note.stop(ctx.currentTime + 0.05);
    notes.clear();
  }

  function update(minutes: number, paused: boolean, atBell = false, error = 0) {
    if (paused || document.hidden || ctx.state !== 'running') return hush();
    const now = ctx.currentTime;
    if (previous === undefined || minutes < previous) {
      output.gain.setTargetAtTime(1, now, 0.02);
      previous = beatMinutes = minutes;
      lastBeat = now;
      nextTick = now + 0.09;
      nextCall = now + 0.8;
    }

    // Advance on the audio clock to avoid animation frame jitter. Compress
    // fast-forward into a faster escapement without transposing the village.
    if (now + 0.07 >= nextTick) {
      const speed = (minutes - beatMinutes) / Math.max(0.001, now - lastBeat);
      const interval = speed > 6 ? 0.25 : speed > 1 ? 1 / 3 : 0.5;
      tick = !tick;
      nextTick = Math.max(nextTick, now);
      play(sounds.tick, nextTick, tick ? 1.07 : 0.91, 0.075 * Math.sqrt(interval));
      nextTick += interval * (1 + (tick ? 0.32 : -0.32) * error);
      lastBeat = now;
      beatMinutes = minutes;
    }

    const hour = Math.floor(minutes / 60);
    // The mechanical hammer tests once a minute and sounds three times at
    // the quarter. Let the complete sequence be heard beside the tower.
    const { minute, quarter, index } = bellBeat(minutes);
    const struck = previous < minute || bellBeat(previous).index !== index;
    if ((atBell || quarter) && struck && now >= nextBell) {
      play(sounds.bell, now, quarter ? [1, 1.25, 1.5][index] : 1, atBell ? 0.075 : 0.037, -0.16);
      nextBell = now + 0.13;
      nextCall = now + 1.5;
    }
    previous = minutes;

    if (now >= nextCall) {
      const day = hour % 24 >= 6 && hour % 24 < 19;
      const pan = Math.random() * 1.4 - 0.7;
      const pitch = 0.9 + Math.random() * 0.2;
      if (day) {
        play(sounds.bird, now, pitch, 0.014, pan);
        play(sounds.bird, now + 0.21, pitch * 1.18, 0.009, pan);
        if (Math.random() < 0.5) play(sounds.bird, now + 0.74, pitch * 0.89, 0.006, -pan);
      } else {
        for (let i = 0; i < 3; i++) play(sounds.cricket, now + 0.36 * i, pitch, 0.005, pan);
      }
      nextCall = now + (day ? 4 : 1.6) * (1 + Math.random());
    }
  }

  function wind() {
    for (let i = 0; i < 8; i++)
      play(sounds.tick, ctx.currentTime + i * 0.1, 1.58 - (i % 2) * 0.31, 0.083, 0.25);
  }
  function strike() {
    const now = ctx.currentTime;
    play(sounds.tick, now, 0.83, 0.16, 0.1);
    play(sounds.bell, now + 0.018, 0.56, 0.105, 0.08);
    play(sounds.tick, now + 0.3, 1.2, 0.075, -0.3);
  }
  function chime(index: number) {
    const scale = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26, 28];
    const tone = 0.45 * 2 ** (scale[index % scale.length] / 12);
    play(sounds.bell, ctx.currentTime, tone, 0.14);
  }
  return { update, hush, wind, strike, chime };
}

export function soundscape() {
  let ctx: AudioContext | undefined;
  let watch: ReturnType<typeof movement> | undefined;
  let enabled = false;
  function wake() {
    if (ctx && ctx.state !== 'running') void ctx.resume().catch(() => {});
  }
  function toggle() {
    if (!enabled) {
      try {
        const Audio =
          window.AudioContext ??
          (window as Window & { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
        if (!Audio) return false;
        ctx ??= new Audio();
        wake();
        watch ??= movement(ctx);
      } catch {
        return false;
      }
    } else watch?.hush();
    enabled = !enabled;
    return enabled;
  }
  // A hidden tab may never receive another animation frame.
  document.addEventListener('visibilitychange', () => {
    if (document.hidden) watch?.hush();
    else if (enabled) wake();
  });
  function update(minutes: number, paused: boolean, atBell = false, error = 0) {
    if (enabled) watch?.update(minutes, paused, atBell, error);
  }
  return {
    toggle,
    update,
    chime: (index: number) => {
      if (enabled) watch?.chime(index);
    },
    strike: () => {
      if (enabled) watch?.strike();
    },
    wind: () => {
      if (enabled) watch?.wind();
    },
  };
}
