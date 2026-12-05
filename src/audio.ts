import type { BoardEvent } from './contracts.ts';

export function createAudio() {
  let context: AudioContext | undefined;
  let noise: AudioBuffer | undefined;
  let enabled = true;

  function unlock() {
    if (!enabled) return;
    try {
      context ??= new AudioContext();
      if (context.state === 'suspended') void context.resume().catch(() => {});
    } catch {
      enabled = false;
    }
  }

  function play(event: BoardEvent) {
    if (!enabled || !context || context.state !== 'running') return;
    if (event.type === 'guide' || event.type === 'flick' || event.type === 'scoop') return;
    if (event.type === 'pop' && event.fromStrike) return;
    const sound = context;
    const now = sound.currentTime;
    if (!noise) {
      noise = sound.createBuffer(1, Math.floor(sound.sampleRate * 0.25), sound.sampleRate);
      const samples = noise.getChannelData(0);
      for (let i = 0; i < samples.length; i++) samples[i] = Math.random() * 2 - 1;
    }

    const profile = {
      pop: { frequency: 1400, duration: 0.08, volume: 0.25 },
      'deck-strike': { frequency: 1400, duration: 0.08, volume: 0.25 },
      catch: { frequency: 2100, duration: 0.04, volume: 0.11 },
      land: { frequency: 560, duration: 0.10, volume: 0.27 },
      grind: { frequency: 2800, duration: 0.22, volume: 0.19 },
      bail: { frequency: 1100, duration: 0.15, volume: 0.23 },
    }[event.type];

    const source = sound.createBufferSource();
    source.buffer = noise;
    const filter = sound.createBiquadFilter();
    filter.type = 'bandpass';
    filter.frequency.value = profile.frequency;
    filter.Q.value = event.type === 'grind' ? 1.8 : 0.75;
    const gain = sound.createGain();
    const impact = event.type === 'land' ? Math.min(1.25, 0.5 + event.impact * 0.45) : 1;
    gain.gain.setValueAtTime(profile.volume * impact, now);
    gain.gain.exponentialRampToValueAtTime(0.001, now + profile.duration);
    source.connect(filter).connect(gain).connect(sound.destination);
    source.start(now);
    source.stop(now + profile.duration);
  }

  function toggle() {
    enabled = !enabled;
    if (enabled) unlock();
    return enabled;
  }

  return { unlock, play, toggle };
}
