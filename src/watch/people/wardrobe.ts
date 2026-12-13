import { jacket } from './costumes/jacket.ts';
import { limbs } from './costumes/limbs.ts';
import { surface } from './surface.ts';
import { sewLoad } from './work.ts';
import { head } from './head.ts';
import type { Tailor } from './cut.ts';
import type { Rig, Person } from './rig.ts';
import type { Department } from '../world/duties.ts';
import {
  blued,
  boot,
  brass,
  bronze,
  enamel,
  gold,
  leather,
  linen,
  silver,
  steel,
  tan,
  teal,
} from '../heart/keeper/palette.ts';

// The five shops have their own uniform. The same cut and dyes follow a
// worker between a wide street shot and the close inspection of their watch.
const shops: Record<Department, readonly [coat: number, trim: number, lacquer: number]> = {
  spring: [teal, 0xb9662f, 0x0c3942],
  gears: [0x802f23, 0xd59049, 0x522023],
  balance: [0x21415e, 0x84bfba, 0x0d2942],
  dial: [0xc3b193, 0x944332, 0x213942],
  chime: [0x442432, 0xc47348, 0x371b2c],
};
export type Uniform = {
  coat: number;
  trim: number;
  lacquer: number;
  long: boolean;
  apron: boolean;
  id: number;
};
export function dress(c: Tailor, rig: Rig, person: Person, index: number) {
  const { name, job, tool } = person;
  const id = person.costume?.palette ?? (name === 'Rosa' ? 8 : name === 'Nell' ? 5 : index);
  const section = person.section ?? (name === 'Rosa' ? 'chime' : name === 'Nell' ? 'dial' : 'spring');
  const [coat, trim, lacquer] = shops[section];
  const long = person.costume?.longCoat ?? (section === 'chime' || section === 'dial' || id % 3 === 1);
  const apron = section === 'gears' || tool === 'oil' || id % 4 === 0;
  const uniform = { coat, trim, lacquer, long, apron, id };
  rig.longCoat = long;
  c.resetFinishes();
  for (const tint of [gold, brass, bronze, blued, steel, silver]) c.finishFor(tint, surface.brass);
  for (const tint of [boot, leather, tan]) c.finishFor(tint, surface.leather);
  for (const tint of [enamel, lacquer]) c.finishFor(tint, surface.enamel);
  c.finishFor(linen, surface.linen);
  sewLoad(c, rig.load.id, tool);
  limbs(c, rig, uniform);
  jacket(c, rig, uniform);
  c.append(rig.head.id, head({ id, job, hat: lacquer, trim, tool }, c.detailed), 56, 328);
}
