// The palette travels with the vertices so different materials can share a
// single skinned mesh and a single shader. Keep IDs stable across detail levels.
export const surface = {
  wool: 0,
  linen: 1,
  leather: 2,
  brass: 3,
  enamel: 4,
  glass: 5,
  reticle: 6,
} as const;
export type Surface = (typeof surface)[keyof typeof surface];
