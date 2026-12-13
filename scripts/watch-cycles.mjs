// Offline still of the actual chamber. Run from the repository root with Node 24:
// node scripts/watch-cycles.mjs /tmp/Hourvale-Cycles.png --width 1600 --samples 18
import { mkdtemp, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { execFileSync } from 'node:child_process';
import * as THREE from 'three';
import { GLTFExporter } from 'three/addons/exporters/GLTFExporter.js';
import { vault } from '../src/watch/heart/vault.ts';
import { keeper } from '../src/watch/heart/keeper.ts';
import { bearing } from '../src/watch/heart/bearing.ts';

// The binary-only exporter needs just this one browser method. Keeping the
// exporter headless also skips browser-only surface maps and screen effects.
globalThis.FileReader = class {
  async readAsArrayBuffer(blob) {
    this.result = await blob.arrayBuffer();
    this.onloadend();
  }
};

function chamber() {
  const room = vault(),
    figure = keeper(),
    pivot = bearing();
  room.update(0, -1);
  figure.update(5, 1, 0);
  pivot.update(5, 0, 1, 0);
  const scene = new THREE.Scene();
  scene.add(room.group, figure.group, pivot.group);
  let foundJewel = false;
  scene.traverse((object) => {
    if (!object.isMesh) return;
    const m = object.material;
    // The keeper packs roughness into the green channel of a repeating
    // RGBA map. Transfer its mean before Cycles adds physical-scale grain.
    if (m.roughnessMap?.isDataTexture) {
      const pixels = m.roughnessMap.image.data;
      let green = 0;
      for (let i = 1; i < pixels.length; i += 4) green += pixels[i];
      m.roughness *= green / ((255 * pixels.length) / 4);
      m.roughnessMap = m.bumpMap = null;
    }
    if (m.isShaderMaterial && /ruby/i.test(m.name + ' ' + object.name)) {
      // Keep the exact cut. Cycles will trace refraction through its facets.
      object.material = new THREE.MeshStandardMaterial({ name: 'Corundum' });
      foundJewel = true;
    } else if (m.isShaderMaterial || (m.isMeshBasicMaterial && m.transparent)) {
      // Lamp halos and painted contact shadows are already traced by Cycles.
      object.visible = false;
    } else if (m.isMeshBasicMaterial) {
      // Each socket bank has a uniform filament tint baked into its vertices.
      const bank = m.vertexColors && object.geometry.attributes.color;
      const emissive = bank ? new THREE.Color().fromBufferAttribute(bank, 0) : m.color;
      object.material = new THREE.MeshStandardMaterial({
        color: 0,
        emissive,
        emissiveIntensity: bank ? 18 : 4,
      });
    }
  });
  if (!foundJewel) throw Error('Expected the rose-cut ruby in the bearing');
  return scene;
}

const [output, ...options] = process.argv.slice(2);
if (!output?.toLowerCase().endsWith('.png')) throw Error('Pass an output PNG path');
const oidn = process.env.OIDN_PATH;
if (oidn) options.push('--raw');
const temp = await mkdtemp(join(tmpdir(), 'hourvale-'));
try {
  const file = join(temp, 'heart.glb');
  const binary = await new GLTFExporter().parseAsync(chamber(), { binary: true });
  await writeFile(file, new Uint8Array(binary));
  execFileSync(
    'blender',
    [
      '-b',
      '--factory-startup',
      '-t',
      '2',
      '--python-exit-code',
      '1',
      '-P',
      'art/watch/heart.py',
      '--',
      file,
      resolve(output),
      ...options,
    ],
    { stdio: 'inherit' },
  );
  // Keep external OIDN and Blender's image libraries in separate processes.
  if (oidn) {
    execFileSync('python', ['art/watch/heart/denoise.py', resolve(output)], {
      env: { ...process.env, PYTHONPATH: oidn },
      stdio: 'inherit',
    });
  }
} finally {
  await rm(temp, { recursive: true, force: true });
}
