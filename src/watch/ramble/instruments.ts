import { beatRate, Crown, Regulator } from './instruments/action.ts';
import { comparator, crownFace } from './instruments/face.ts';
import './instruments.css';

type Station = 'spring' | 'balance';

export function instruments(
  host: HTMLElement,
  wind: () => void,
  solved: (id: Station) => void,
  close: () => void,
  restored: ReadonlySet<string>,
) {
  const crown = new Crown();
  const regulator = new Regulator();
  if (restored.has('spring')) crown.rotate(2 * Math.PI);
  if (restored.has('balance')) regulator.restore();
  let station: Station | undefined;
  let drag:
    | { id: number; x: number; y: number; hub: number; startX: number; startY: number; tap: boolean }
    | undefined;
  let elapsed = 0;
  const events = new AbortController();
  const { signal } = events;
  const still = matchMedia('(prefers-reduced-motion: reduce)');
  host.innerHTML = `
    <div class="bench-caption">
      <h2></h2>
      <p id="benchHint"></p>
    </div>
    <button type="button" class="bench-back">
      <svg viewBox="0 0 24 24" aria-hidden="true"><path d="M11 5l-7 7 7 7M4 12h16"/></svg>
      Return
    </button>
    <div class="bench-tools">
      <button type="button" class="bench-ring" aria-label="Turn crown clockwise" aria-describedby="benchHint benchState">
        ${crownFace}
      </button>
      <div class="bench-gauge">
        ${comparator}
        <div class="bench-rate">
          <span aria-hidden="true">−</span>
          <input type="range" min="0" max="100" step="2" aria-label="Regulator" aria-describedby="benchHint" />
          <span aria-hidden="true">+</span>
        </div>
      </div>
      <div class="bench-feedback">
        <span id="benchState" role="status"></span>
        <span class="bench-dots" aria-hidden="true"><i></i><i></i><i></i></span>
      </div>
    </div>`;
  function find<T extends Element = HTMLElement>(selector: string) {
    return host.querySelector<T>(selector)!;
  }
  const heading = find('h2'),
    hint = find('#benchHint'),
    status = find('#benchState');
  const back = find<HTMLButtonElement>('.bench-back');
  const ring = find<HTMLButtonElement>('.bench-ring');
  const wheel = find('.bench-wheel'),
    charge = find('.bench-charge');
  const gauge = find('.bench-gauge'),
    slider = find<HTMLInputElement>('input');
  const reference = find('.bench-reference'),
    actual = find('.bench-signal');
  const marks = host.querySelectorAll('.bench-dots i');

  function finished() {
    return station === 'spring' ? crown.done : regulator.done;
  }
  function describe(message: string) {
    if (status.textContent !== message) status.textContent = message;
  }
  function paint() {
    const spring = station === 'spring';
    const done = finished();
    const count = spring ? crown.clicks : regulator.beats;
    host.toggleAttribute('data-complete', done);
    marks.forEach((mark, i) => mark.toggleAttribute('data-lit', i < count));
    if (spring) {
      charge.setAttribute('stroke-dashoffset', String(1 - crown.fraction));
      wheel.setAttribute('transform', `rotate(${360 * crown.fraction})`);
      ring.setAttribute('aria-disabled', String(done));
      describe(done ? 'Wound' : `${Math.floor(crown.fraction * 360 + 1e-6)}° / 360°`);
    } else {
      const deviation = regulator.deviation;
      const message = done
        ? 'In time'
        : deviation < 0
          ? 'Too slow  →'
          : deviation > 0
            ? '←  Too fast'
            : 'Steady…';
      slider.value = String(regulator.setting);
      slider.disabled = done;
      slider.setAttribute('aria-valuetext', `${regulator.setting} · ${message}`);
      describe(message);
    }
    if (done) {
      heading.textContent = spring ? 'Mainspring wound' : 'Balance tuned';
      hint.textContent = spring ? 'The spring stores power for the gears.' : 'Each swing releases one tooth.';
    }
  }
  function complete(id: Station) {
    endDrag();
    back.focus({ preventScroll: true });
    solved(id);
  }
  function turn(action: () => void) {
    if (station !== 'spring' || crown.done) return;
    const before = crown.clicks;
    action();
    for (let i = before; i < crown.clicks; i++) wind();
    paint();
    if (crown.done) complete('spring');
  }
  function endDrag() {
    if (!drag) return;
    const { id } = drag;
    drag = undefined;
    if (host.hasPointerCapture(id)) host.releasePointerCapture(id);
    crown.release();
  }
  function leave() {
    if (!station) return;
    endDrag();
    station = undefined;
    close();
  }
  back.addEventListener('click', leave, { signal });
  // The rim accepts relative motion from any starting angle. The large
  // empty area over the movement is also a turning surface. No projected
  // 3D point or camera orientation participates in input.
  host.addEventListener(
    'pointerdown',
    (e) => {
      if (!station || e.button !== 0 || back.contains(e.target as Node) || e.target === slider) return;
      // Keep keyboard focus inside the instrument when the scenery is touched.
      e.preventDefault();
      if (station !== 'spring' || crown.done || drag) return;
      const onRing = ring.contains(e.target as Node);
      const { left, top, width, height } = (onRing ? ring : host).getBoundingClientRect();
      const x = left + width / 2,
        y = top + height / 2,
        hub = Math.min(width, height) * (onRing ? 0.16 : 0.075);
      drag = { id: e.pointerId, x, y, hub, startX: e.clientX, startY: e.clientY, tap: onRing };
      host.setPointerCapture(e.pointerId);
      crown.sample(e.clientX - x, e.clientY - y, hub);
    },
    { signal },
  );
  host.addEventListener(
    'pointermove',
    (e) => {
      if (!drag || e.pointerId !== drag.id) return;
      const { x, y, hub, startX, startY } = drag;
      if (drag.tap && Math.hypot(e.clientX - startX, e.clientY - startY) < 5) return;
      drag.tap = false;
      turn(() => crown.sample(e.clientX - x, e.clientY - y, hub));
    },
    { signal },
  );
  host.addEventListener(
    'pointerup',
    (e) => {
      if (drag?.id !== e.pointerId) return;
      const { tap, x, y, hub, startX, startY } = drag;
      if (tap && Math.hypot(e.clientX - startX, e.clientY - startY) < 5) step();
      else turn(() => crown.sample(e.clientX - x, e.clientY - y, hub));
      endDrag();
    },
    { signal },
  );
  for (const name of ['pointercancel', 'lostpointercapture'] as const)
    host.addEventListener(
      name,
      (e) => {
        if (drag?.id === e.pointerId) endDrag();
      },
      { signal },
    );
  window.addEventListener('resize', endDrag, { signal });
  window.addEventListener('blur', endDrag, { signal });
  document.addEventListener('visibilitychange', endDrag, { signal });
  function step() {
    turn(() => crown.rotate(Math.PI / 6));
  }
  ring.addEventListener(
    'click',
    (e) => {
      if (!e.detail) step();
    },
    { signal },
  );
  slider.addEventListener(
    'input',
    () => {
      if (station !== 'balance' || regulator.done) return;
      regulator.set(slider.valueAsNumber);
      paint();
      update(0);
    },
    { signal },
  );
  host.addEventListener(
    'keydown',
    (e) => {
      if (!station || e.altKey || e.ctrlKey || e.metaKey) return;
      e.stopPropagation();
      if (e.key === 'Escape') {
        e.preventDefault();
        leave();
      } else if (e.key === 'Tab') {
        e.preventDefault();
        const control = station === 'spring' ? ring : slider;
        (finished() || document.activeElement === control ? back : control).focus({ preventScroll: true });
      } else if (station === 'spring' && ['ArrowRight', 'ArrowUp'].includes(e.key)) {
        e.preventDefault();
        step();
      }
    },
    { signal },
  );

  function update(dt: number) {
    if (station !== 'balance') return;
    const before = regulator.beats;
    regulator.advance(dt);
    if (before !== regulator.beats) {
      paint();
      if (regulator.done) complete('balance');
    }
    if (still.matches && dt > 0 && before === regulator.beats) return;
    elapsed += dt;
    const phase = still.matches ? 0 : -48 * ((elapsed * beatRate) % 1);
    const error = regulator.deviation;
    reference.setAttribute('transform', `translate(${phase} 0)`);
    actual.setAttribute('transform', `translate(${phase + 20 * error} 0)`);
  }
  function open(id: Station) {
    endDrag();
    station = id;
    const spring = id === 'spring';
    host.toggleAttribute('data-winding', spring);
    heading.textContent = spring ? 'Wind the mainspring' : 'Tune the balance';
    hint.textContent = spring
      ? 'Drag the crown one turn clockwise.'
      : 'Slide the regulator until the waves meet.';
    ring.hidden = !spring;
    gauge.hidden = spring;
    paint();
    update(0);
    (finished() ? back : spring ? ring : slider).focus({ preventScroll: true });
  }
  function dispose() {
    endDrag();
    station = undefined;
    events.abort();
    host.replaceChildren();
    host.removeAttribute('data-complete');
    host.removeAttribute('data-winding');
  }
  return {
    open,
    update,
    dispose,
    get balanceError() {
      return Math.abs(regulator.deviation);
    },
  };
}
