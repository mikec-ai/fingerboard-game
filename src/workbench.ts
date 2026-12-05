import { TEAK_34 } from './board-catalog.ts';
import type { createWorkbenchPreview } from './workbench-preview.ts';
import './workbench.css';

const PARTS = [
  {
    group: 'Deck',
    label: 'Deck',
    name: '34 mm PROlific',
    detail: 'Five-ply maple popsicle with medium kicks and concave.',
    swatch: 'maple',
  },
  {
    group: 'Trucks',
    label: 'Trucks',
    name: 'Gen2 Prodigy',
    detail: 'Color-matched trucks with locknut kingpins, strengthened axles, and molded pivot cups.',
    swatch: 'steel',
  },
  {
    group: 'Wheels',
    label: 'Wheels',
    name: 'CNC Lathe Ultraspin',
    detail: 'Standard bearing wheels with stainless steel locknuts and nylon inserts.',
    swatch: 'wheel',
  },
  {
    group: 'Bushings',
    label: 'Bushings',
    name: '61A Pro Duro Bubble',
    detail: 'Color-matched, custom-molded silicone bushings.',
    swatch: 'silicone',
  },
  {
    group: 'Grip',
    label: 'Grip',
    name: 'PROlific Foam Tape',
    detail: 'Textured foam grip.',
    swatch: 'grip',
  },
] as const;

type Part = (typeof PARTS)[number];

interface WorkbenchOptions {
  onEquip: (setupId: string) => void;
  onClose: () => void;
}

function find<T extends HTMLElement>(parent: HTMLElement, selector: string): T {
  const element = parent.querySelector<T>(selector);
  if (!element) throw new Error(`Missing workbench element: ${selector}`);
  return element;
}

function partMarkup(part: Part) {
  return `<li>
    <button type="button" class="workbench-part" aria-pressed="false" data-part="${part.group}">
      <span class="workbench-chip workbench-chip--${part.swatch}" aria-hidden="true"></span>
      <span class="workbench-part-label">${part.label}</span>
      <span class="workbench-part-name">${part.name}</span>
    </button>
  </li>`;
}

export function createWorkbench({ onEquip, onClose }: WorkbenchOptions) {
  const dialog = document.createElement('dialog');
  dialog.className = 'workbench';
  dialog.setAttribute('aria-labelledby', 'workbench-title');
  dialog.innerHTML = `
    <header class="workbench-header">
      <strong class="workbench-heading">Workbench</strong>
      <button type="button" class="workbench-back">Back to bench</button>
    </header>
    <div class="workbench-content">
      <figure class="workbench-stage">
        <img class="workbench-hero" alt="Maple fingerboard underside with silver trucks and dark wheels" hidden>
        <canvas class="workbench-canvas" tabindex="-1" aria-hidden="true"
          aria-label="Inspect the fingerboard with the arrow keys. Press plus or minus to zoom, or Home to reset."></canvas>
        <figcaption class="workbench-stage-bar">
          <span class="workbench-view-status" role="status">Loading board preview</span>
          <button type="button" class="workbench-inspect" hidden>Inspect in 3D</button>
          <button type="button" class="workbench-reset" hidden>Reset view</button>
        </figcaption>
      </figure>

      <section class="workbench-specs" aria-label="Board setup">
        <div class="workbench-details">
          <p class="workbench-subtitle">34 mm PROlific Gen2</p>
          <h2 id="workbench-title">Out of the Woods</h2>
          <h3 class="workbench-parts-heading">Parts</h3>
          <ul class="workbench-parts">${PARTS.map(partMarkup).join('')}</ul>
          <p class="workbench-part-detail" aria-live="polite" hidden></p>
          <p class="workbench-credit">Reference specs from <a target="_blank" rel="noopener noreferrer">Teak Tuning</a></p>
        </div>
        <div class="workbench-actions">
          <button type="button" class="workbench-equip">Equip setup</button>
        </div>
      </section>
    </div>`;

  const stage = find<HTMLElement>(dialog, '.workbench-stage');
  const canvas = find<HTMLCanvasElement>(dialog, '.workbench-canvas');
  const photo = find<HTMLImageElement>(dialog, '.workbench-hero');
  const status = find<HTMLElement>(dialog, '.workbench-view-status');
  const inspect = find<HTMLButtonElement>(dialog, '.workbench-inspect');
  const reset = find<HTMLButtonElement>(dialog, '.workbench-reset');
  const detail = find<HTMLElement>(dialog, '.workbench-part-detail');
  const back = find<HTMLButtonElement>(dialog, '.workbench-back');
  const equip = find<HTMLButtonElement>(dialog, '.workbench-equip');
  const source = find<HTMLAnchorElement>(dialog, '.workbench-credit a');
  const buttons = Array.from(dialog.querySelectorAll<HTMLButtonElement>('[data-part]'));

  source.href = TEAK_34.referenceUrl;
  let currentSetup: string | undefined;
  let selectedPart: Part | undefined;
  let returnFocus: HTMLElement | undefined;
  let preview: Awaited<ReturnType<typeof createWorkbenchPreview>> | undefined;
  let loading: Promise<void> | undefined;
  let photoSettled = false;
  let photoReady = false;
  let previewAvailable = false;
  let previewFailed = false;
  let requestedLive = false;

  function showPreview() {
    const live = previewAvailable && (requestedLive || (photoSettled && !photoReady));
    const focusCanvas = live && document.activeElement === inspect;
    stage.dataset.preview = live ? 'live' : 'still';
    canvas.tabIndex = live ? 0 : -1;
    canvas.setAttribute('aria-hidden', String(!live));
    reset.hidden = !live;
    inspect.hidden = live || previewFailed || Boolean(preview && !previewAvailable);
    inspect.setAttribute('aria-disabled', String(requestedLive && Boolean(loading)));
    if (focusCanvas) canvas.focus();
    if (live) {
      status.textContent = matchMedia('(pointer: coarse)').matches
        ? 'Drag to rotate · Pinch to zoom'
        : 'Drag to rotate · Scroll to zoom';
    } else if (requestedLive && loading) {
      status.textContent = 'Loading 3D preview';
    } else if (photoReady) {
      status.textContent = 'Still view';
    } else if (loading || !photoSettled) {
      status.textContent = 'Loading board preview';
    } else {
      status.textContent = 'Board preview unavailable';
    }
  }

  photo.addEventListener('load', () => {
    photoSettled = true;
    photoReady = true;
    photo.hidden = false;
    showPreview();
  });
  photo.addEventListener('error', () => {
    photoSettled = true;
    photoReady = false;
    photo.hidden = true;
    if (dialog.open) initializePreview();
    showPreview();
  });

  function selectPart(part?: Part) {
    selectedPart = part;
    if (part) {
      requestedLive = true;
      initializePreview();
    }
    detail.hidden = !part;
    detail.textContent = part?.detail ?? '';
    for (const button of buttons) {
      button.setAttribute('aria-pressed', String(button.dataset.part === part?.group));
    }
    preview?.focus(part?.group);
    showPreview();
  }

  function initializePreview() {
    if (preview || loading) return;
    loading = import('./workbench-preview.ts')
      .then(({ createWorkbenchPreview }) => createWorkbenchPreview(canvas, TEAK_34.modelUrl, (available) => {
        previewAvailable = available;
        showPreview();
      }))
      .then((result) => {
        preview = result;
        previewAvailable = true;
        preview.focus(selectedPart?.group);
      })
      .catch(() => {
        previewAvailable = false;
        previewFailed = true;
      })
      .finally(() => {
        loading = undefined;
        showPreview();
      });
    showPreview();
  }

  function open(currentSetupId?: string) {
    if (dialog.open) return;
    const active = document.activeElement;
    returnFocus = active instanceof HTMLElement ? active : undefined;
    currentSetup = currentSetupId;
    requestedLive = false;
    previewFailed = false;
    equip.textContent = currentSetup === TEAK_34.id ? 'Ride equipped setup' : 'Equip and ride';
    selectPart();
    dialog.showModal();
    back.focus();
    if (!photo.hasAttribute('src')) photo.src = TEAK_34.heroUrl;
    if (photoSettled && !photoReady) initializePreview();
    preview?.resize();
  }

  function close() {
    if (!dialog.open) return;
    dialog.close();
    returnFocus?.focus();
    returnFocus = undefined;
    onClose();
  }

  for (const button of buttons) {
    button.addEventListener('click', () => {
      const part = PARTS.find((item) => item.group === button.dataset.part);
      if (part) selectPart(part === selectedPart ? undefined : part);
    });
  }

  inspect.addEventListener('click', () => {
    if (requestedLive && loading) return;
    requestedLive = true;
    initializePreview();
    showPreview();
  });
  reset.addEventListener('click', () => selectPart());
  back.addEventListener('click', close);
  equip.addEventListener('click', () => {
    if (currentSetup !== TEAK_34.id) onEquip(TEAK_34.id);
    close();
  });
  dialog.addEventListener('cancel', (event) => {
    event.preventDefault();
    close();
  });
  document.body.append(dialog);
  return { open, close };
}
