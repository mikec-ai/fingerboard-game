import * as T from 'three';

// Dispose the outgoing stage after detaching the reusable watch assembly.
// Three's material disposal releases programs, not their texture storage.
export function release(scene: T.Scene) {
  const resources = new Set<{ dispose(): void }>();
  scene.traverse((obj) => {
    if (obj instanceof T.Light) resources.add(obj);
    if (obj instanceof T.SkinnedMesh) resources.add(obj.skeleton);
    if (obj instanceof T.InstancedMesh) resources.add(obj);
    if (!(obj instanceof T.Mesh || obj instanceof T.Points || obj instanceof T.Sprite)) return;
    resources.add(obj.geometry);
    for (const material of Array.isArray(obj.material) ? obj.material : [obj.material]) {
      resources.add(material);
      for (const texture of Object.values(material)) {
        if (texture instanceof T.Texture && texture !== scene.environment) resources.add(texture);
      }
    }
  });
  resources.forEach((item) => item.dispose());
  scene.clear();
}
