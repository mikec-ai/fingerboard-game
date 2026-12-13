import type { FurnitureKind } from '../rooms/furniture.ts';
import type { SocietyPlan } from '../sim.ts';
import type { MovementPlan } from './movement.ts';
import type { Group, Vector3 } from 'three';
import type { railway } from '../rail.ts';

export type Placement = readonly [
  kind: FurnitureKind,
  x: number,
  z: number,
  heading?: number,
  height?: number,
];
export interface RoomPlan {
  readonly feature?: string;
  readonly width: number;
  readonly depth: number;
  readonly contents: readonly Placement[];
}
export interface BuildingPlan {
  readonly id: string;
  readonly style: number;
  readonly pose: readonly [x: number, z: number, heading: number];
  readonly scale: number;
  readonly interior?: string;
}
export interface CameraPose {
  readonly target: readonly [number, number, number];
  readonly distance: number;
  readonly yaw: number;
  readonly elevation: number;
}
export interface Lookout extends CameraPose {
  readonly pickRadius?: number;
  readonly requires?: string;
  readonly id: string;
  readonly label: string;
  readonly description: string;
  readonly room?: RoomPlan;
}

export interface StoryStage {
  readonly outdoors: Group;
  readonly rooms?: Readonly<Record<string, Group>>;
  readonly extraStop?: string;
  apply(facts: ReadonlySet<string>): void;
  update(seconds: number, dt: number): void;
}

// A world owns data, assets and art direction. The player, camera, time
// transport, simulation and room loader need no branch for a new world.
export interface WorldPlan {
  readonly opening?: CameraPose;
  readonly buildStory?: () => StoryStage;
  readonly book?: import('../story/book.ts').Book;
  readonly shots: readonly Lookout[];
  readonly name: string;
  readonly society: SocietyPlan;
  readonly buildings: readonly BuildingPlan[];
  readonly movement: MovementPlan;
  readonly models: { readonly driver: string; readonly housing: string };
  readonly lookouts: readonly Lookout[];
  readonly buildTown: (
    grass: HTMLImageElement,
    paving: HTMLImageElement,
    buildings: readonly BuildingPlan[],
  ) => {
    group: Group;
    walkHeight?: number;
    smoke: Vector3[];
    lamps: Vector3[];
    update: (minutes: number, seconds: number, daylight: number) => void;
  };
  readonly buildRail: typeof railway;
}
