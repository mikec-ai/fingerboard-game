// A1 is a fully assigned strip of unit panels, all layers, no unfolding.
// This literal versions both the move semantics and the serialized shape.
export const MODEL = 'crease/strip-a1/v1' as const

export type Move = Readonly<{
  at: number          // world hinge in the initial coordinate frame
  left: boolean       // true turns x < at, false turns x > at
  sense: 'M' | 'V'    // world bend on a face-up panel
}>

export type Program = Readonly<{
  model: typeof MODEL
  pattern: string
  moves: readonly Move[]
}>

export function assertPattern(value: unknown): asserts value is string {
  if (typeof value !== 'string' || !/^[MV]{1,64}$/.test(value))
    throw new Error('Expected a strip with 1–64 M/V bends')
}
