import { RepeatWrapping, SRGBColorSpace, SpotLight, TextureLoader } from 'three';
import type { MeshStandardMaterial, Scene, Texture, WebGLRenderer } from 'three';

export function applyBenchFinish(
  material: MeshStandardMaterial, renderer: WebGLRenderer, repeatX: number, repeatY: number,
) {
  const base = `${import.meta.env.BASE_URL}materials/bench/`;
  const loader = new TextureLoader();
  const anisotropy = Math.min(4, renderer.capabilities.getMaxAnisotropy());
  const configure = (texture: Texture) => {
    texture.anisotropy = anisotropy;
    texture.wrapS = texture.wrapT = RepeatWrapping;
    texture.repeat.set(repeatX, repeatY);
  };
  if (material.map) configure(material.map);
  const maps = [
    { file: 'color.webp', slot: 'map' },
    { file: 'normal.webp', slot: 'normalMap' },
    { file: 'roughness.webp', slot: 'roughnessMap' },
  ] as const;

  for (const { file, slot } of maps) {
    loader.load(`${base}${file}`, (texture) => {
      configure(texture);
      if (slot === 'map') texture.colorSpace = SRGBColorSpace;
      material[slot]?.dispose();
      material[slot] = texture;
      material.needsUpdate = true;
    }, undefined, () => {
      // The table remains playable with its procedural surface.
    });
  }

  material.normalScale.set(0.48, 0.48);
}

export function addBenchLight(scene: Scene) {
  const lamp = new SpotLight(0xffd8ac, 3.4, 0, 0.83, 0.80);
  lamp.position.set(-0.31, 0.94, -0.36);
  lamp.target.position.set(-0.12, 0, 0.09);
  scene.add(lamp, lamp.target);
}
