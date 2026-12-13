// The working crown turns inside a fixed, engraved chapter ring.
// All distances on this face are in a 200-unit square.
const graduations = Array.from(
  { length: 72 },
  (_, i) =>
    `<path transform="rotate(${i * 5})" d="M0 -88v${i % 6 === 0 ? 9 : i % 2 === 0 ? 6 : 3}" stroke-width="${i % 6 === 0 ? 2 : 1}"/>`,
).join('');
const knurl = Array.from({ length: 40 }, (_, i) => `<path transform="rotate(${i * 9})" d="M0 -49v7"/>`).join(
  '',
);
const stops = [0, 120, 240]
  .map((angle) => `<path transform="rotate(${angle})" d="M0 -97l4.5 5 -4.5 5 -4.5 -5Z" fill="#ffe0a2"/>`)
  .join('');
export const crownFace = `
<svg class="bench-crown" viewBox="-100 -100 200 200" aria-hidden="true">
 <defs>
  <linearGradient id="benchBrass" x1="0%" y1="0%" x2="84%" y2="100%">
   <stop stop-color="#945d31"/><stop offset=".2" stop-color="#ffe7a6"/>
   <stop offset=".4" stop-color="#e2ad5e"/><stop offset=".63" stop-color="#995631"/>
   <stop offset=".84" stop-color="#ffebae"/><stop offset="1" stop-color="#b78042"/>
  </linearGradient>
  <radialGradient id="benchEnamel" cx="38%" cy="15%" r="85%">
   <stop stop-color="#334654"/><stop offset="1" stop-color="#08141e"/>
  </radialGradient>
 </defs>
 <circle r="95" fill="#07121dee" stroke="url(#benchBrass)" stroke-width="2"/>
 <g opacity=".85">${graduations}</g>
 <circle r="67" stroke="#bfa07855" stroke-width="4"/>
 <circle class="bench-charge" r="67" stroke-width="5" pathLength="1" stroke-dasharray="1" stroke-dashoffset="1" transform="rotate(-90)"/>
 ${stops}
 <circle r="50" fill="url(#benchBrass)" stroke="#2c1c11" stroke-width="2"/>
 <g class="bench-wheel">
  <g stroke="#60351f" stroke-width="2">${knurl}</g>
  <circle r="41" fill="url(#benchEnamel)" stroke="#553920" stroke-width="3"/>
  <circle r="37" stroke="url(#benchBrass)"/>
  <path d="M0 -77l8 15 -8 8 -8 -8Z" stroke="#fff0c7" fill="url(#benchBrass)"/>
 </g>
 <g stroke="#ffe5ab" stroke-width="3.2">
  <path class="bench-turn" d="M0 20a20 20 0 1 1 20 -20m-7 -6l7 9 8 -10"/>
  <path class="bench-check" d="M-17 0l12 12 23 -25"/>
 </g>
</svg>`;

// A periodic strip translates under a narrow window. No SVG path
// reconstruction or geometry measurements are needed in the frame loop.
const wave = 'M-192 22' + 'q12 -32 24 0t24 0'.repeat(14);
export const comparator = `
<svg class="bench-waves" viewBox="0 0 240 44" preserveAspectRatio="none" aria-hidden="true">
 <path d="M0 22H240M60 0v44M120 0v44M180 0v44" stroke="#ffe2b235" stroke-width="1"/>
 <path class="bench-reference" d="${wave}" stroke-width="2" />
 <path class="bench-signal" d="${wave}" stroke="#a2dcff" stroke-width="2"/>
</svg>`;
