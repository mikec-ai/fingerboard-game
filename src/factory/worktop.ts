import { Group, Mesh, MeshStandardMaterial, PlaneGeometry, RepeatWrapping, SRGBColorSpace, TextureLoader } from 'three';

// Poly Haven, Dark Wood (CC0), resized and toned for the factory.
// https://polyhaven.com/a/dark_wood
export function makeWorktop(): Group {
  const group = new Group();
  const material = new MeshStandardMaterial({ color: 0x492c1e, roughness: 0.62 });
  const surface = new Mesh(new PlaneGeometry(80, 80), material);
  surface.name = 'Walnut worktop';
  surface.rotation.x = -Math.PI / 2;
  surface.receiveShadow = true;
  group.add(surface);

  const loader = new TextureLoader().setPath("./");
  const files = { map: 'wood.webp', normalMap: 'wood-normal.webp', roughnessMap: 'wood-rough.webp' } as const;
  material.normalScale.setScalar(0.75);
  for (const slot of Object.keys(files) as (keyof typeof files)[]) {
    loader.load(files[slot], texture => {
      texture.wrapS = texture.wrapT = RepeatWrapping;
      texture.repeat.set(5, 7);
      texture.anisotropy = 4;
      if (slot === 'map') {
        texture.colorSpace = SRGBColorSpace;
        material.color.set(0xdaf2ff);
      }
      if (slot === 'roughnessMap') material.roughness = 0.98;
      material[slot] = texture;
      material.needsUpdate = true;
    });
  }
  return group;
}
