import * as T from 'three';
import { contacts } from './people/contact.ts';
import { cloth } from './people/cloth.ts';
import { Tailor } from './people/cut.ts';
import { rig, type Person } from './people/rig.ts';
import { dress } from './people/wardrobe.ts';

// All figures share a skeleton palette. One indexed mesh serves the distant
// crowd. Up to four individual portraits replace their ranges near the camera.
// Garments and faces are sewn once, even when a user revisits a character.
export function villagers(count: number) {
  const group = new T.Group();
  group.name = 'Townsfolk';
  const bones: T.Bone[] = [];
  const figures = Array.from({ length: count }, (_, i) => rig(group, bones, i));
  // Bind in the actors' shared local frame, independent of a room's scale.
  const inverses = bones.map((bone) => {
    const offset = new T.Vector3();
    for (let current: T.Object3D = bone; current !== group; current = current.parent!)
      offset.sub(current.position);
    return new T.Matrix4().makeTranslation(offset.x, offset.y, offset.z);
  });
  const skeleton = new T.Skeleton(bones, inverses);
  const material = cloth();
  const shadows = contacts(count);
  group.add(shadows.group);
  function bind(geometry: T.BufferGeometry, name: string) {
    const mesh = new T.SkinnedMesh(geometry, material);
    mesh.name = name;
    mesh.bind(skeleton, new T.Matrix4());
    mesh.frustumCulled = false;
    mesh.boundingSphere = new T.Sphere(new T.Vector3(), 10);
    mesh.castShadow = mesh.receiveShadow = true;
    group.add(mesh);
    return mesh;
  }
  function overview(people: readonly Person[]) {
    const cut = new Tailor(false);
    const spans = figures.map((figure, i) => {
      const start = cut.indexCount;
      dress(cut, figure, people[i], i);
      return { start, end: cut.indexCount };
    });
    const mesh = bind(cut.finish(), 'Street ensemble');
    const index = mesh.geometry.getIndex()!;
    index.setUsage(T.DynamicDrawUsage);
    const order = index.array.slice();

    // Preserve contiguous triangles for visible figures. Hidden figures
    // consume no vertex work and stay in the same pose as their close-up.
    return (active: Uint8Array) => {
      let length = 0;
      for (let i = 0; i < spans.length; i++) {
        if (!active[i]) continue;
        const { start, end } = spans[i];
        index.array.set(order.subarray(start, end), length);
        length += end - start;
      }
      mesh.geometry.setDrawRange(0, length);
      mesh.visible = length > 0;
      index.needsUpdate = true;
    };
  }

  const near = new Map<number, T.SkinnedMesh>();
  const projected = new T.Vector3();
  const priority = new Float32Array(count);
  const candidates: number[] = [];
  const visible = new Uint8Array(count);
  visible.fill(255);
  let previousTime = 0;
  let updateOverview: ReturnType<typeof overview> | undefined;
  function update(people: readonly Person[], seconds: number, camera?: T.Camera) {
    material.clock.value = seconds;
    if (people.length !== count) throw new Error('Town roster and figure count differ');
    const stage = count <= 2;
    // The wide walking lens can see a great many tiny keepers. Spend
    // machining detail where a figure fills at least 6% of the height.
    // A loupe magnifies projection[5], so it promotes its subject too.
    const walking = camera instanceof T.PerspectiveCamera && camera.fov >= 55;
    const reach2 = walking ? ((camera.projectionMatrix.elements[5] * 0.2) / 0.06) ** 2 : 134;
    if (!stage && !updateOverview) updateOverview = overview(people);
    const dt = Math.max(0, seconds - previousTime);
    previousTime = seconds;
    candidates.length = 0;
    shadows.begin();
    for (let i = 0; i < count; i++) {
      const person = people[i];
      if (person.activity === 'Sleeping') continue;
      figures[i].move(person, seconds, dt);
      shadows.stamp(figures[i]);
      if (stage) {
        candidates.push(i);
        continue;
      }
      if (!camera || camera.position.lengthSq() === 0) continue;
      projected.set(person.x, 0.214 + group.position.y, person.z);
      const d2 = projected.distanceToSquared(camera.position);
      const retained = near.get(i)?.visible;
      if (d2 > reach2 * (retained ? 1.24 : 1)) continue;
      projected.project(camera);
      if (Math.abs(projected.x) < 1.13 && Math.abs(projected.y) < 1.23 && Math.abs(projected.z) <= 1) {
        // Follow mode frames a resident at the centre. Keep them detailed
        // when a nearer pedestrian crosses at the edge of the screen.
        const radius2 = projected.x ** 2 + projected.y ** 2;
        priority[i] = d2 * (1 + 2 * radius2) * (retained ? 0.92 : 1);
        candidates.push(i);
      }
    }
    shadows.end();
    if (candidates.length > 4) {
      candidates.sort((a, b) => priority[a] - priority[b]);
      candidates.length = 4;
    }
    // First encounters used to construct four complete skinned portraits
    // in a single turn. Keep their low-detail twins moving while queued.
    if (walking && !stage) {
      let next = -1;
      for (const i of candidates) if (!near.has(i) && (next < 0 || priority[i] < priority[next])) next = i;
      for (let i = candidates.length - 1; i >= 0; i--)
        if (candidates[i] !== next && !near.has(candidates[i])) candidates.splice(i, 1);
    }
    let dirty = false;
    for (let i = 0; i < count; i++) {
      const detail = candidates.includes(i);
      let mesh = near.get(i);
      if (detail && !mesh) {
        const cut = new Tailor(true);
        dress(cut, figures[i], people[i], i);
        mesh = bind(cut.finish(), people[i].name ?? people[i].job);
        near.set(i, mesh);
      }
      if (mesh) mesh.visible = detail;
      const low = Number(!detail && people[i].activity !== 'Sleeping');
      if (visible[i] !== low) {
        visible[i] = low;
        dirty = true;
      }
    }
    if (dirty) updateOverview?.(visible);
  }
  return { group, update, facing: (index: number) => figures[index].yaw };
}
