import './map.css';
import { deck, spans } from './path.ts';
import { nodes, edges } from '../map.ts';
import { type Stop, type Walker, jobs, ready } from './journey.ts';
import { el } from '../ui.ts';

const coord = (x: number, z: number) => [150 + x * 11.35, 109 + z * 11.35];

// Label centres in the chart's 300 × 256 viewBox. Keep the streets and
// visitor at their real coordinates. Fine leader lines connect the two.
const labels: Record<string, [number, number, string?]> = {
  spring: [196, 236, 'Wind'],
  balance: [117, 237, 'Tune'],
  ruby: [247, 194, 'Ruby'],
  dial: [53, 194, 'XIII'],
  square: [184, 117, 'Square'],
  bakery: [93, 128, 'Bakery'],
  station: [135, 201, 'Station'],
  garden: [250, 159, 'Orrery'],
  mill: [63, 87, 'Mill'],
  h0: [44, 123],
  h1: [110, 82],
  h2: [99, 48],
  h3: [134, 44],
  h4: [169, 44],
  h5: [164, 81],
  h6: [201, 71],
  h7: [236, 90],
  h8: [236, 124],
  h9: [190, 154],
  h10: [155, 166],
  h11: [112, 164],
};

function position(node: HTMLElement, x: number, y: number) {
  node.style.left = x / 3 + '%';
  node.style.top = y / 2.56 + '%';
}

export function chart(stops: Stop[], go: (s: Stop) => void, close: () => void) {
  const canvas = el('walkChart').querySelector<HTMLElement>('.chartFace')!;
  const list = el('chartList'),
    toggle = el('chartToggle'),
    pointer = el('chartYou');
  const xy = (id: string) => (deck[id] ? coord(deck[id][0], deck[id][2]) : coord(...nodes[id]));
  const lines = (pairs: string[][]) => pairs.map(([a, b]) => 'M' + xy(a) + 'L' + xy(b)).join('');
  const hatch = Array.from(
    { length: 60 },
    (_, i) => `<path transform="rotate(${i * 6} 150 109)" d="M150 9v${i % 5 ? 3 : 7}"/>`,
  ).join('');
  const places = stops.filter((s) => s.id !== 'junction');
  const rooms = places.filter((s) => s.door);
  const leaders = places.map((s) => {
    const [x, y] = labels[s.id] ?? coord(s.x, s.z);
    return `M${coord(s.x, s.z)}L${x},${y}`;
  });
  canvas.querySelector('svg')!.innerHTML = `
    <circle cx="150" cy="109" r="101" fill="#ce9c4e09"/>
    <g stroke-width=".65">${hatch}</g>
    <path d="${lines(edges)}" stroke-width="1.65"/>
    <path d="${lines(spans)}" stroke="#f3c783" stroke-width="3.8"/>
    <path d="${lines(spans)}" stroke="#171711" stroke-dasharray="1 2"/>
    <path d="${leaders.join('')}" stroke="#bd985f" stroke-dasharray="1.5 2"/> `;

  canvas.querySelectorAll('button').forEach((b) => b.remove());
  list.replaceChildren();
  const entries = places.map((stop) => {
    const [x, y, label] = labels[stop.id] ?? coord(stop.x, stop.z);
    const pin = document.createElement('button');
    position(pin, x, y);
    pin.dataset.walkTo = stop.id;
    pin.textContent = label ?? '⌂';
    pin.className = label ? 'namedPin' : 'roofPin';
    pin.title = stop.name;
    pin.setAttribute('aria-label', 'Walk to ' + stop.name);
    const item = document.createElement('button');
    item.dataset.walkPlace = stop.id;
    item.textContent = stop.name;
    if (jobs.some((id) => stop.id === id) || stop.id === 'dial') {
      pin.classList.add('workPin');
      item.classList.add('workPin');
    }
    item.onclick = pin.onclick = () => {
      close();
      go(stop);
    };
    canvas.append(pin);
    return { stop, pin, item, cottage: !label };
  });
  // Group the landmarks first, then alphabetize the cottage names.
  entries.sort(
    (a, b) =>
      Number(a.cottage) - Number(b.cottage) || (a.cottage ? a.stop.name.localeCompare(b.stop.name) : 0),
  );
  list.append(...entries.map(({ item }) => item));
  const bridge = document.createElement('button');
  bridge.textContent = 'Service bridge';
  bridge.dataset.walkPlace = 'junction';
  bridge.onclick = () => {
    close();
    go(stops.find((s) => s.id === 'junction')!);
  };
  list.prepend(bridge);
  function showList(value: boolean) {
    canvas.hidden = value;
    list.hidden = !value;
    toggle.setAttribute('aria-expanded', String(value));
    toggle.textContent = value ? 'Show map' : 'All places';
    list.scrollTop = 0;
  }
  toggle.onclick = () => showList(!!list.hidden);

  return (found: Set<string>, walker: Walker, bells: number) => {
    showList(false);
    const [x, z] = coord(walker.pos.x, walker.pos.z);
    position(pointer, x, z);
    pointer.style.rotate = walker.yaw + 'rad';
    for (const { stop, pin, item } of entries) {
      pin.toggleAttribute('data-done', found.has(stop.id));
      item.toggleAttribute('data-done', found.has(stop.id));
    }
    let clue = 'Wind the spring, tune the balance and set the ruby to open XIII.';
    if (ready(found)) clue = 'Walk to XIII or enter the tower in the square.';
    if (found.has('dial')) clue = 'You rang ' + bells + ' of 13 bells. Return through the tower or XIII.';
    if (bells === 13) clue = 'All thirteen bells have rung. See their stars on the doors in the square.';
    el('chartClue').textContent = clue;
    el('chartHomes').textContent =
      rooms.filter((s) => found.has(s.id)).length + ' of ' + rooms.length + ' doors opened';
  };
}
