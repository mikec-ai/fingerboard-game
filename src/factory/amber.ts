import {
  AdditiveBlending, BackSide, Color, DataTexture, ExtrudeGeometry, Float32BufferAttribute,
  Group, InstancedMesh, LinearFilter, Mesh, MeshPhysicalMaterial, MeshStandardMaterial,
  Object3D, PlaneGeometry, MeshBasicMaterial, Shape, SphereGeometry, Sprite, SpriteMaterial,
} from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';

export function makeMarble(): Group {
  const group = new Group();
  const steel = new Mesh(new SphereGeometry(0.30, 48, 32), new MeshPhysicalMaterial({
    color: 0xd3dce3, metalness: 0.96, roughness: 0.145, clearcoat: 0.25, clearcoatRoughness: 0.08,
  }));
  steel.castShadow = true;
  steel.receiveShadow = true;
  group.add(steel);
  return group;
}

// Shared falloff for the light inside the resin and the spill on the bench.
function makeFalloff() {
  const size = 64;
  const pixels = new Uint8Array(size * size * 4);
  pixels.fill(255);
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      const radius = Math.hypot(x + 0.5 - size / 2, y + 0.5 - size / 2) / (size / 2);
      pixels[(y * size + x) * 4 + 3] = 255 * Math.max(0, 1 - radius * radius) ** 3;
    }
  }
  const texture = new DataTexture(pixels, size, size);
  texture.magFilter = LinearFilter;
  texture.minFilter = LinearFilter;
  texture.needsUpdate = true;
  return texture;
}

function makeInlay() {
  const arrow = new Shape();
  arrow.moveTo(-0.15, -0.27);
  arrow.lineTo(0.20, 0);
  arrow.lineTo(-0.15, 0.27);
  arrow.lineTo(-0.15, 0.16);
  arrow.lineTo(0.052, 0);
  arrow.lineTo(-0.15, -0.16);
  arrow.closePath();
  const geometry = new ExtrudeGeometry(arrow, {
    depth: 0.009, bevelSize: 0.006, bevelThickness: 0.004, bevelSegments: 2,
  });
  const inlay = new Mesh(geometry, new MeshStandardMaterial({
    color: 0xffdf81, metalness: 0.74, roughness: 0.23, emissive: 0xffbd49, emissiveIntensity: 0.17,
  }));
  inlay.rotation.x = -Math.PI / 2;
  inlay.position.y = 1.08;
  return inlay;
}

export function makeAmber() {
  const group = new Group();
  const geometry = new RoundedBoxGeometry(1.08, 1.08, 1.08, 5, 0.13);
  const positions = geometry.getAttribute('position');
  const colors = new Float32Array(positions.count * 3);
  const burnt = new Color(0x9e3305);
  const gold = new Color(0xffb825);
  const tint = new Color();
  for (let i = 0; i < positions.count; i++) {
    const height = positions.getY(i) / 1.08 + 0.5;
    tint.lerpColors(burnt, gold, height).toArray(colors, i * 3);
  }
  geometry.setAttribute('color', new Float32BufferAttribute(colors, 3));

  // A dark inner wall gives the cube optical depth without rendering a
  // transmission pass for the whole scene on mobile GPUs.
  const inner = new Mesh(geometry, new MeshStandardMaterial({
    vertexColors: true, side: BackSide, roughness: 0.26, emissive: 0xff5a00,
  }));
  inner.position.y = 0.54;
  inner.castShadow = true;
  group.add(inner);

  const shell = new Mesh(geometry, new MeshPhysicalMaterial({
    vertexColors: true, roughness: 0.14, clearcoat: 1, clearcoatRoughness: 0.07,
    ior: 1.56, transparent: true, depthWrite: false, opacity: 0.54, emissive: 0xff6800,
  }));
  shell.position.y = 0.54;
  shell.renderOrder = 2;
  group.add(shell, makeInlay());

  const bubbleMaterial = new MeshStandardMaterial({
    color: 0xffcc65, roughness: 0.16, metalness: 0.55, emissive: 0xffae24,
  });
  const bubbles = new InstancedMesh(new SphereGeometry(1, 10, 8), bubbleMaterial, 42);
  const instance = new Object3D();
  const fraction = (i: number, step: number) => (i * step) % 1;
  for (let i = 1; i <= bubbles.count; i++) {
    instance.position.set(
      (fraction(i, 0.618) - 0.5) * 0.91,
      0.09 + fraction(i, 0.414) * 0.89,
      (fraction(i, 0.732) - 0.5) * 0.89,
    );
    instance.scale.setScalar(0.007 + 0.026 * fraction(i, 0.317) ** 4);
    instance.updateMatrix();
    bubbles.setMatrixAt(i - 1, instance.matrix);
  }
  group.add(bubbles);

  const map = makeFalloff();
  const core = new Sprite(new SpriteMaterial({
    map, color: 0xffc23f, blending: AdditiveBlending, depthWrite: false, toneMapped: false,
  }));
  core.renderOrder = 1;
  core.scale.set(1.42, 1.42, 1);
  core.raycast = () => {};
  const spill = new Mesh(new PlaneGeometry(2.85, 2.85), new MeshBasicMaterial({
    map, color: 0xff850b, blending: AdditiveBlending, depthWrite: false, transparent: true, toneMapped: false,
  }));
  spill.rotation.x = -Math.PI / 2;
  spill.position.y = 0.009;
  spill.raycast = () => {};
  group.add(core, spill);

  function update(time: number, charge: number) {
    const brightness = charge * (0.9 + 0.1 * Math.sin(3.6 * time));
    inner.material.emissiveIntensity = 0.13 + brightness * 1.45;
    shell.material.emissiveIntensity = 0.08 + brightness * 0.65;
    bubbleMaterial.emissiveIntensity = 0.10 + brightness * 2.4;
    core.material.opacity = 0.13 + brightness;
    core.position.set(0.13 * charge * Math.sin(time * 2.8), 0.48 + 0.08 * charge * Math.cos(time * 3.1), 0.08);
    spill.material.opacity = 0.08 + brightness * 0.74;
  }
  update(0, 0);
  return { group, update };
}
