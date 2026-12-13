import { duty } from '../world/duties.ts';
import { mechanicalViews } from '../world/instrument.ts';
export { residentsFor } from './society.ts';
import type { Realm } from './path.ts';
import { islandMap } from './path.ts';
import { society } from './society.ts';
import { islands } from './islands.ts';
import { islandRoom, roomView } from '../world/homes.ts';
import { seed } from '../land.ts';
import type { WorldPlan, Lookout } from '../world/blueprint.ts';

const kits = {
  tide: () => import('./tide.ts'),
  stars: () => import('./stars.ts'),
  bloom: () => import('./bloom.ts'),
};
export async function generate(base: WorldPlan, spec: Realm): Promise<WorldPlan> {
  const kit = await kits[spec.theme]();
  const { ring, graph } = islandMap(spec, seed(spec.seed));
  const plan = society(spec.theme, spec.seed, graph);
  const core = { tide: 'Lantern reef', stars: 'The observatory', bloom: 'The glass gardens' }[spec.theme];
  const lookouts: Lookout[] = [
    {
      id: 'village',
      label: spec.name,
      description: 'The islands',
      target: [0, 0.5, 0],
      distance: 30,
      yaw: 0.1,
      elevation: 0.74,
    },
    {
      id: 'core',
      label: core,
      description: 'Heart of the watch',
      target: [0, 2.85, 0],
      distance: 15.8,
      yaw: 0.32,
      elevation: 0.37,
    },
    ...mechanicalViews(base.movement, 'island'),
  ];
  const buildings = ring.map(({ at, radius, angle }, i) => {
    const [x, z] = at(radius);
    const keeper = duty(plan.residents[i].name, i, true);
    lookouts.push({
      id: 'h' + i,
      label: plan.residents[i].name + '’s island',
      description: keeper.title,
      target: [x, 0.86, z],
      distance: 8.1,
      yaw: angle + Math.PI + 0.3,
      elevation: 0.51,
    });
    const interior = 'home-' + (i + 1);
    const room = islandRoom(spec.theme, i);
    lookouts.push({
      id: interior,
      room,
      label: plan.residents[i].name + '’s home',
      description: keeper.title,
      ...roomView(room, 0.38, 0.45),
    });
    return { id: 'h' + i, interior, pose: [x, z, angle + Math.PI] as const, scale: 1, style: i };
  });
  return {
    ...base,
    book: undefined,
    buildStory: undefined,
    shots: [],
    opening: { ...lookouts[0], distance: 34 },
    lookouts,
    buildings,
    name: spec.name,
    society: plan,
    buildTown: () => islands(spec, ring, kit, base.movement),
  };
}
