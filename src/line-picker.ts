import { BENCH, CURB, RAIL } from './contracts.ts';
import { LINE_PRESETS, type LinePoint, type LineRoute, type ViewDirection } from './line-route.ts';
import './line-picker.css';

interface LinePickerOptions {
  onSelect: (route: LineRoute, direction: ViewDirection) => void;
  onClose: () => void;
}

type Mark = 'start' | 'finish';

const TABLE_WIDTH = BENCH.maxX - BENCH.minX;
const TABLE_DEPTH = BENCH.halfWidth * 2;
const MIN_LINE_LENGTH = 0.18;
const MARK_BOUNDS = { minX: -0.43, maxX: 0.49, minZ: -0.205, maxZ: 0.205 };
const NUDGES: Readonly<Record<string, LinePoint>> = {
  ArrowUp: { x: 0, z: -1 },
  ArrowDown: { x: 0, z: 1 },
  ArrowLeft: { x: -1, z: 0 },
  ArrowRight: { x: 1, z: 0 },
};

function find<T extends HTMLElement>(dialog: HTMLDialogElement, selector: string) {
  const element = dialog.querySelector<T>(selector);
  if (!element) throw new Error(`Missing line picker element: ${selector}`);
  return element;
}

function clamp(value: number, min: number, max: number) {
  return Math.max(min, Math.min(value, max));
}

function xPercent(x: number) {
  return (x - BENCH.minX) / TABLE_WIDTH * 100;
}

function zPercent(z: number) {
  return (z + BENCH.halfWidth) / TABLE_DEPTH * 100;
}

function position(element: HTMLElement, point: LinePoint) {
  element.style.left = `${xPercent(point.x)}%`;
  element.style.top = `${zPercent(point.z)}%`;
}

function length(start: LinePoint, finish: LinePoint) {
  return Math.hypot(finish.x - start.x, finish.z - start.z);
}

export function createLinePicker({ onSelect, onClose }: LinePickerOptions) {
  const dialog = document.createElement('dialog');
  dialog.className = 'line-picker';
  dialog.setAttribute('aria-labelledby', 'line-picker-title');
  dialog.innerHTML = `
    <header class="line-picker-header">
      <h2 id="line-picker-title">Choose a line</h2>
      <button type="button" class="line-picker-close">Cancel</button>
    </header>
    <div class="line-picker-content">
      <figure class="line-picker-figure">
        <figcaption class="line-picker-map-caption">
          <span>Bench layout</span>
          <span class="line-picker-length"></span>
        </figcaption>
        <div class="line-picker-map" role="group" aria-label="Top-down map of Offcut Bench" aria-describedby="line-picker-map-guide">
          <span class="line-picker-safe-area" aria-hidden="true"></span>
          <span class="line-picker-tape" aria-hidden="true"></span>
          <span class="line-picker-obstacle line-picker-rail" aria-hidden="true"><span>Rail</span></span>
          <span class="line-picker-obstacle line-picker-curb" aria-hidden="true"><span>Curb</span></span>
          <span class="line-picker-path" aria-hidden="true"></span>
          <button type="button" class="line-picker-mark line-picker-mark-start" data-mark="start"
            aria-label="Move start mark" aria-describedby="line-picker-map-guide"><span aria-hidden="true">Start</span></button>
          <button type="button" class="line-picker-mark line-picker-mark-finish" data-mark="finish"
            aria-label="Move finish mark" aria-describedby="line-picker-map-guide"><span aria-hidden="true">Finish</span></button>
        </div>
        <p id="line-picker-map-guide" class="line-picker-guide"></p>
      </figure>
      <section class="line-picker-options" aria-label="Line choices">
        <div class="line-picker-presets"></div>
        <button type="button" class="line-picker-design" aria-pressed="false">Design a line</button>
        <div class="line-picker-edit" role="group" aria-label="Mark to move" hidden>
          <button type="button" class="line-picker-edit-start" aria-pressed="true">Start</button>
          <button type="button" class="line-picker-edit-finish" aria-pressed="false">Finish</button>
        </div>
      </section>
    </div>
    <footer class="line-picker-footer">
      <div class="line-picker-selection" role="status"></div>
      <div class="line-picker-direction" role="group" aria-label="Screen direction">
        <span>Screen direction</span>
        <button type="button" data-view-direction="right" aria-label="Left to right">→</button>
        <button type="button" data-view-direction="left" aria-label="Right to left">←</button>
      </div>
      <button type="button" class="line-picker-apply">Use line</button>
    </footer>
  `;

  const map = find<HTMLDivElement>(dialog, '.line-picker-map');
  map.style.aspectRatio = `${TABLE_WIDTH} / ${TABLE_DEPTH}`;
  const mapGuide = find(dialog, '.line-picker-guide');
  const mapLength = find(dialog, '.line-picker-length');
  const safeArea = find(dialog, '.line-picker-safe-area');
  const tape = find(dialog, '.line-picker-tape');
  const rail = find(dialog, '.line-picker-rail');
  const curb = find(dialog, '.line-picker-curb');
  const path = find(dialog, '.line-picker-path');
  const marks = {
    start: find<HTMLButtonElement>(dialog, '.line-picker-mark-start'),
    finish: find<HTMLButtonElement>(dialog, '.line-picker-mark-finish'),
  };
  const cancel = find<HTMLButtonElement>(dialog, '.line-picker-close');
  const design = find<HTMLButtonElement>(dialog, '.line-picker-design');
  const edit = find(dialog, '.line-picker-edit');
  const editButtons = {
    start: find<HTMLButtonElement>(dialog, '.line-picker-edit-start'),
    finish: find<HTMLButtonElement>(dialog, '.line-picker-edit-finish'),
  };
  const selection = find(dialog, '.line-picker-selection');
  const apply = find<HTMLButtonElement>(dialog, '.line-picker-apply');
  const presetList = find(dialog, '.line-picker-presets');
  const directions = Array.from(dialog.querySelectorAll<HTMLButtonElement>('[data-view-direction]'));
  let direction: ViewDirection = 'right';
  for (const button of directions) {
    button.addEventListener('click', () => {
      direction = button.dataset.viewDirection === 'left' ? 'left' : 'right';
      render();
    });
  }

  position(safeArea, { x: MARK_BOUNDS.minX, z: MARK_BOUNDS.minZ });
  safeArea.style.width = `${(MARK_BOUNDS.maxX - MARK_BOUNDS.minX) / TABLE_WIDTH * 100}%`;
  safeArea.style.height = `${(MARK_BOUNDS.maxZ - MARK_BOUNDS.minZ) / TABLE_DEPTH * 100}%`;
  position(tape, { x: -0.147, z: -0.088 });
  tape.style.height = `${0.20 / TABLE_DEPTH * 100}%`;
  position(rail, { x: RAIL.minX, z: RAIL.z });
  rail.style.width = `${(RAIL.maxX - RAIL.minX) / TABLE_WIDTH * 100}%`;
  position(curb, { x: CURB.minX, z: CURB.minZ });
  curb.style.width = `${(CURB.maxX - CURB.minX) / TABLE_WIDTH * 100}%`;
  curb.style.height = `${(CURB.maxZ - CURB.minZ) / TABLE_DEPTH * 100}%`;

  let active: LineRoute;
  let selected: LineRoute;
  let designing = false;
  let mark: Mark = 'start';
  let editFeedback: string | undefined;
  let returnFocus: HTMLElement | undefined;
  let drag: { id: number; mark: Mark; offset: LinePoint } | undefined;

  const presets = LINE_PRESETS.map((route) => {
    const button = document.createElement('button');
    button.type = 'button';
    button.className = 'line-picker-preset';
    button.textContent = route.name;
    button.addEventListener('click', () => {
      selected = route;
      designing = false;
      editFeedback = undefined;
      render();
    });
    presetList.append(button);
    return { button, route };
  });

  function render() {
    const distance = length(selected.start, selected.finish);
    const angle = Math.atan2(selected.finish.z - selected.start.z, selected.finish.x - selected.start.x);
    position(path, selected.start);
    path.style.width = `${distance / TABLE_WIDTH * 100}%`;
    path.style.transform = `rotate(${angle}rad)`;
    position(marks.start, selected.start);
    position(marks.finish, selected.finish);
    mapLength.textContent = `${Math.round(distance * 100)} cm`;
    map.dataset.designing = String(designing);
    map.dataset.mark = mark;
    map.setAttribute('aria-label', `${selected.name} on the top-down map of Offcut Bench`);
    mapGuide.textContent = designing
      ? 'Tap or drag marks. Arrow keys move a focused mark.'
      : 'Pick a preset or design your own path.';
    edit.hidden = !designing;
    design.setAttribute('aria-pressed', String(designing));
    for (const key of ['start', 'finish'] as const) {
      marks[key].disabled = !designing;
      editButtons[key].setAttribute('aria-pressed', String(mark === key));
    }
    for (const { button, route } of presets) {
      button.setAttribute('aria-pressed', String(!designing && selected.id === route.id));
    }
    for (const button of directions) {
      button.setAttribute('aria-pressed', String(button.dataset.viewDirection === direction));
    }
    const isActive = selected.id === active.id &&
      length(selected.start, active.start) < 0.001 && length(selected.finish, active.finish) < 0.001;
    const summary = editFeedback ?? (isActive ? `${selected.name} · Current line` : `${selected.name} · Ready to use`);
    if (selection.textContent !== summary) selection.textContent = summary;
  }

  function moveMark(key: Mark, point: LinePoint) {
    const next = {
      x: clamp(point.x, MARK_BOUNDS.minX, MARK_BOUNDS.maxX),
      z: clamp(point.z, MARK_BOUNDS.minZ, MARK_BOUNDS.maxZ),
    };
    const otherMark = key === 'start' ? 'finish' : 'start';
    editFeedback = undefined;
    if (length(next, selected[otherMark]) < MIN_LINE_LENGTH) {
      editFeedback = 'Keep the marks at least 18 cm apart.';
    } else {
      selected = { ...selected, [key]: next };
    }
    render();
  }

  function mapPoint(event: PointerEvent): LinePoint {
    const bounds = map.getBoundingClientRect();
    return {
      x: BENCH.minX + (event.clientX - bounds.left) / bounds.width * TABLE_WIDTH,
      z: -BENCH.halfWidth + (event.clientY - bounds.top) / bounds.height * TABLE_DEPTH,
    };
  }

  function open(route: LineRoute, viewDirection: ViewDirection) {
    if (dialog.open) return;
    returnFocus = document.activeElement instanceof HTMLElement ? document.activeElement : undefined;
    active = route;
    selected = route;
    direction = viewDirection;
    designing = route.id === 'custom';
    mark = 'start';
    editFeedback = undefined;
    render();
    dialog.showModal();
    cancel.focus();
  }

  function close() {
    if (dialog.open) dialog.close();
  }

  dialog.addEventListener('close', () => {
    drag = undefined;
    returnFocus?.focus();
    returnFocus = undefined;
    onClose();
  });
  cancel.addEventListener('click', close);
  design.addEventListener('click', () => {
    if (designing) {
      marks[mark].focus();
      return;
    }
    selected = { ...selected, id: 'custom', name: 'Custom line' };
    designing = true;
    editFeedback = undefined;
    render();
  });
  for (const key of ['start', 'finish'] as const) {
    editButtons[key].addEventListener('click', () => {
      mark = key;
      editFeedback = undefined;
      render();
    });
    marks[key].addEventListener('keydown', (event) => {
      const direction = NUDGES[event.key];
      if (!direction) return;
      event.preventDefault();
      event.stopPropagation();
      mark = key;
      const step = event.shiftKey ? 0.05 : 0.01;
      moveMark(key, { x: selected[key].x + direction.x * step, z: selected[key].z + direction.z * step });
    });
  }

  map.addEventListener('pointerdown', (event) => {
    if (!designing || drag || event.button !== 0) return;
    const point = mapPoint(event);
    const target = event.target instanceof Element ? event.target.closest<HTMLButtonElement>('.line-picker-mark') : null;
    const key = target?.dataset.mark;
    if (key === 'start' || key === 'finish') mark = key;
    const offset = target ? {
      x: selected[mark].x - point.x,
      z: selected[mark].z - point.z,
    } : { x: 0, z: 0 };
    drag = { id: event.pointerId, mark, offset };
    map.setPointerCapture(event.pointerId);
    event.preventDefault();
    moveMark(mark, { x: point.x + offset.x, z: point.z + offset.z });
  });

  map.addEventListener('pointermove', (event) => {
    if (event.pointerId !== drag?.id) return;
    const point = mapPoint(event);
    moveMark(drag.mark, { x: point.x + drag.offset.x, z: point.z + drag.offset.z });
  });

  for (const eventName of ['pointerup', 'pointercancel', 'lostpointercapture'] as const) {
    map.addEventListener(eventName, (event) => {
      if (event.pointerId === drag?.id) drag = undefined;
    });
  }

  apply.addEventListener('click', () => {
    onSelect(selected, direction);
    close();
  });

  document.body.append(dialog);
  return { open, close };
}
