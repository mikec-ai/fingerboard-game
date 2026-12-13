import * as T from 'three';
import { finishMetal } from '../render/patina.ts';
import { workshop } from './meridian/workshop.ts';
import { dial } from './meridian/dial.ts';
import { engine } from './meridian/engine.ts';
import { choir } from './meridian/choir.ts';
import { heavens, radiance } from './meridian/heavens.ts';

export function meridian(environment: T.Texture) {
  const scene = new T.Scene();
  scene.name = 'The thirteenth hour';
  scene.environment = environment;
  scene.environmentIntensity = 0.265;
  scene.background = new T.Color(0x020822);
  scene.fog = new T.FogExp2(0x07143b, 0.055);
  const light = new T.DirectionalLight(0xffd596, 2.17);
  light.position.set(-4.4, 5.6, 2.73);
  const blue = new T.DirectionalLight(0x92c3ff, 2.13);
  blue.position.set(3.43, 2.6, -4.65);
  const moon = new T.PointLight(0x80dfff, 5.4, 9.55, 2);
  moon.position.y = 1.83;
  const sky = new T.HemisphereLight(0x8bb9ff, 0xef732b, 0.37);
  scene.add(light, blue, moon, sky);
  const mill = workshop();
  const halo = radiance();
  const stars = heavens(scene);
  const platform = dial(scene, mill);
  const planet = engine(scene, mill, halo);
  const chorus = choir(scene, mill, halo);
  if (typeof document !== 'undefined')
    scene.traverse((node) => {
      if (node instanceof T.Mesh) finishMetal(node);
    });
  function update(seconds: number) {
    const complete = chorus.update(seconds);
    stars(seconds, complete);
    platform(seconds, complete);
    planet(seconds);
  }
  update(0);
  return { scene, update, bells: chorus.bells, strike: chorus.strike };
}
