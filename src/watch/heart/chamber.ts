import * as T from 'three';
import { bearing } from './bearing.ts';
import { keeper } from './keeper.ts';
import { vault } from './vault.ts';
import { light } from './light.ts';
import type { Performance } from './score.ts';

export function chamber(environment: T.Texture) {
  const scene = new T.Scene();
  const setting = bearing(),
    artisan = keeper(),
    walls = vault();
  scene.add(walls.group, setting.group, artisan.group);
  const pulse = light(scene, environment);
  function update({ seconds, turns, press, impulse, sinceRelease }: Performance['state']) {
    artisan.update(seconds, press, impulse);
    setting.update(seconds, turns, press, impulse);
    walls.update(turns, sinceRelease);
    pulse(impulse);
  }
  return { scene, update };
}
