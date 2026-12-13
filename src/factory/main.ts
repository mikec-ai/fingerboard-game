import './style.css';
import { workshop } from './scene.ts';
import { createMachineAudio } from './audio.ts';
import { AmberCharge, descent, levels, shoot } from './physics.ts';

const el = (id: string) => document.getElementById(id)!;
const canvas = el('workshop') as HTMLCanvasElement;
const { source, ball, bell, block, guide, ballDial, render, project, unproject } = workshop(canvas);
const audio = createMachineAudio();
const action = el('action') as HTMLButtonElement;
const help = document.querySelector('dialog')!;
const charge = new AmberCharge();
const home = { x: -1.46, z: -0.62 };
let index = 0,
  angle = 0,
  speed = 0,
  elapsed = 0,
  time = 0;
let replay = false;
let drag: { id: number; x: number; y: number; fire: boolean } | undefined;
const labels = {
  ready: ['Release marble', 'Send the steel marble down the ramp.'],
  rolling: ['Rolling…', 'Watch the amber.'],
  charged: ['Place amber', 'Motion stored. Drag the amber to the other marble.'],
  aimed: ['Fire', 'Drag from the marble to aim. Tap the amber to fire.'],
  flying: ['In motion…', ''],
  missed: ['Adjust aim', 'Just missed. Try a different angle.'],
  won: ['Next experiment', 'The amber passed the motion on.'],
};
type Phase = keyof typeof labels;
let phase: Phase = 'ready';
function enter(next: Phase) {
  phase = next;
  elapsed = 0;
  drag = undefined;
  document.body.dataset.phase = next;
  const complete = next === 'won' && index === levels.length - 1;
  el('goal').textContent =
    next === 'won' ? (complete ? 'All three bells rang' : 'Bell struck!') : 'Ring the bell';
  el('number').textContent = String(index + 1).padStart(2, '0');
  el('hint').textContent = replay ? '' : labels[next][1];
  action.textContent = replay ? 'Replaying…' : complete ? 'Play again' : labels[next][0];
  action.disabled = replay || next === 'rolling' || next === 'flying';
  guide.visible = next === 'aimed';
  ballDial.visible = ['ready', 'rolling', 'charged', 'aimed'].includes(next);
}
function reset(again = false) {
  audio.reset();
  replay = again;
  if (!again) angle = 0;
  charge.release();
  const level = levels[index];
  const start = descent(0);
  source.position.set(start.x, start.y, home.z);
  block.position.set(home.x, 0, home.z);
  block.rotation.y = 0;
  ball.position.set(level.ball.x, 0.3, level.ball.z);
  bell.position.set(level.bell.x, 0, level.bell.z);
  guide.position.set(level.ball.x, 0.14, level.ball.z);
  enter('ready');
  if (again) advance();
}
function place(fraction = 1) {
  const target = levels[index].ball;
  block.position.set(
    home.x + (target.x - 0.84 * Math.cos(angle) - home.x) * fraction,
    0.45 * Math.sin(fraction * Math.PI),
    home.z + (target.z - 0.84 * Math.sin(angle) - home.z) * fraction,
  );
  block.rotation.y = -angle * fraction;
  guide.rotation.y = -angle;
}
function advance() {
  switch (phase) {
    case 'ready':
      audio.play('roll');
      enter('rolling');
      break;
    case 'missed': {
      // Restore the snapshot immediately before launch.
      const start = levels[index].ball;
      ball.position.set(start.x, 0.3, start.z);
      charge.capture(speed);
      place();
      enter('aimed');
      break;
    }
    case 'charged':
      place();
      audio.play('snap');
      enter('aimed');
      break;
    case 'aimed':
      speed = charge.release();
      audio.play('release');
      enter('flying');
      break;
    case 'won':
      index = (index + 1) % levels.length;
      reset();
      break;
  }
}
function turn(delta: number) {
  if (phase !== 'aimed' || replay) return;
  angle += (delta * Math.PI) / 12;
  place();
  audio.play('rotate');
}
function screen(object: typeof ball, height = object.position.y) {
  return project(object.position.x, height, object.position.z);
}
function near(e: PointerEvent, p: { x: number; y: number }, size = 40) {
  return Math.hypot(e.clientX - p.x, e.clientY - p.y) < size;
}
function scale() {
  const a = project(0, 0, 0),
    b = project(1, 0, 0);
  return Math.hypot(b.x - a.x, b.y - a.y);
}
canvas.onpointerdown = (e) => {
  if (drag || replay || e.button !== 0) return;
  const radius = Math.max(34, scale() * 0.84);
  const onBlock = near(e, screen(block, 0.54), radius);
  if (phase === 'ready' && near(e, screen(source), radius)) {
    advance();
    return;
  }
  if (phase === 'charged') {
    if (!onBlock) {
      if (near(e, screen(ball), radius)) advance();
      return;
    }
    audio.play('pick');
  } else if (phase !== 'aimed') return;
  canvas.setPointerCapture(e.pointerId);
  drag = {
    id: e.pointerId,
    x: e.clientX,
    y: e.clientY,
    fire: onBlock && !near(e, screen(ball), scale() * 0.4),
  };
};
function move(e: PointerEvent) {
  if (drag?.id !== e.pointerId) return;
  if (phase === 'charged') {
    const a = unproject(drag.x, drag.y),
      b = unproject(e.clientX, e.clientY);
    block.position.set(home.x + b.x - a.x, 0.18, home.z + b.z - a.z);
  } else if (phase === 'aimed' && !near(e, screen(ball), 14)) {
    const p = screen(ball);
    const a = unproject(p.x, p.y),
      b = unproject(e.clientX, e.clientY);
    angle = Math.atan2(b.z - a.z, b.x - a.x);
    place();
  }
}
canvas.onpointermove = (e) => {
  if (drag && !near(e, drag, 6)) move(e);
};
canvas.onpointerup = (e) => {
  if (drag?.id !== e.pointerId) return;
  if (phase === 'charged') {
    if (near(e, screen(ball), Math.max(56, scale() * 1.45))) advance();
    else block.position.set(home.x, 0, home.z);
  } else if (drag.fire && near(e, drag, 10)) advance();
  else {
    move(e);
    audio.play('rotate');
  }
  drag = undefined;
};
canvas.onlostpointercapture = (e) => {
  if (drag?.id !== e.pointerId) return;
  if (phase === 'charged') block.position.set(home.x, 0, home.z);
  drag = undefined;
};
window.addEventListener('pointerdown', () => audio.unlock(), true);
action.onclick = advance;
el('back').onclick = () => turn(-1);
el('forward').onclick = () => turn(1);
el('reset').onclick = () => reset();
el('replay').onclick = () => reset(true);
el('help').onclick = () => help.showModal();
el('close').onclick = () => help.close();
el('sound').onclick = () => {
  const on = el('sound').getAttribute('aria-pressed') !== 'true';
  audio.setEnabled(on);
  el('sound').setAttribute('aria-pressed', String(on));
};
window.onkeydown = (e) => {
  if (help.open || e.altKey || e.ctrlKey || e.metaKey) return;
  audio.unlock();
  if (e.key.toLowerCase() === 'r') reset();
  if (e.key === 'ArrowLeft') turn(-1);
  if (e.key === 'ArrowRight') turn(1);
  if ((e.code === 'Space' || e.key === 'Enter') && !(e.target instanceof HTMLButtonElement)) {
    e.preventDefault();
    if (!e.repeat && !replay) advance();
  }
};
function update() {
  if (phase === 'rolling') {
    const p = descent(elapsed);
    source.position.set(p.x, p.y, home.z);
    source.rotation.z = -(p.x - descent(0).x) / 0.3;
    if (p.done) {
      charge.capture(p.speed);
      audio.play('capture');
      enter('charged');
    }
  } else if (replay && phase === 'charged') {
    const f = Math.max(0, Math.min(1, (elapsed - 0.45) / 0.9));
    place(f * f * (3 - 2 * f));
    if (f === 1) advance();
  } else if (replay && phase === 'aimed' && elapsed > 0.55) advance();
  else if (phase === 'flying') {
    const p = shoot(levels[index], angle, speed, elapsed);
    ball.position.set(p.x, 0.3, p.z);
    ball.rotation.set(0, -angle, (-elapsed * speed) / 0.3, 'YXZ');
    if (p.done) {
      replay = false;
      audio.play(p.hit ? 'bell' : 'miss');
      enter(p.hit ? 'won' : 'missed');
    }
  }
}
function anchor(id: string, p: { x: number; y: number }, size?: number) {
  const style = el(id + '-anchor').style;
  style.left = p.x + 'px';
  style.top = p.y + 'px';
  if (size) style.setProperty('--halo', size + 'px');
}
let last = performance.now(),
  lastPaint = -Infinity;
function frame(now: number) {
  const dt = document.hidden || help.open ? 0 : Math.min(0.15, (now - last) / 1000);
  last = now;
  time += dt;
  elapsed += dt;
  update();
  // Avoid redrawing the entire workbench at display refresh rate while it is still.
  const idle = phase === 'ready' || phase === 'missed' || (phase === 'won' && elapsed > 1.5);
  if (idle && elapsed > 0.2 && now - lastPaint < 150) {
    requestAnimationFrame(frame);
    return;
  }
  lastPaint = now;
  render(time, charge.speed ? 1 : 0, phase === 'won' ? elapsed : 10);
  anchor('amber', screen(block, 0.54), scale() * 1.8);
  anchor('source', screen(source), scale() * 0.98);
  anchor('ball', screen(ball));
  anchor('bell', screen(bell, 0.3), scale() * 1.9);
  requestAnimationFrame(frame);
}
reset();
requestAnimationFrame(frame);
