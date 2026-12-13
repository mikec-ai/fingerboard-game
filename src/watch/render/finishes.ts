import { MeshStandardMaterial } from 'three';

// Surface families share optical properties across scale. Each piece gets
// an independent finish so setting a texture cannot alter another model.
export const metals = {
  brass: { color: 0xe4a958, metalness: 0.79, roughness: 0.275 },
  gilt: { color: 0xffdc84, metalness: 0.81, roughness: 0.21 },
  steel: { color: 0x364757, metalness: 0.75, roughness: 0.28 },
  silver: { color: 0xc0b7a9, metalness: 0.83, roughness: 0.31 },
  copper: { color: 0xa75c33, metalness: 0.71, roughness: 0.32 },
} as const;
export function metal(alloy: keyof typeof metals, tint?: number, vertexColors = false) {
  const base = metals[alloy];
  return new MeshStandardMaterial({ ...base, color: tint ?? base.color, vertexColors });
}
export function paint(color: number, roughness = 0.79, metalness = 0, emissive = 0) {
  return new MeshStandardMaterial({ color, roughness, metalness, emissive });
}
