import type { Group } from 'three';

const models = new Map<string, Promise<Group>>();

export async function loadBoardModel(url: string): Promise<Group> {
  let model = models.get(url);
  if (!model) {
    model = import('three/addons/loaders/GLTFLoader.js')
      .then(({ GLTFLoader }) => new GLTFLoader().loadAsync(url))
      .then(result => result.scene)
      .catch(error => {
        models.delete(url);
        throw error;
      });
    models.set(url, model);
  }

  // The stage and game have independent object transforms and share GPU inputs.
  return (await model).clone(true);
}
