import test from 'node:test'
import assert from 'node:assert/strict'
import { validate, type Strip } from './model.ts'

test('a strip can have no bends or use the entire safe length', () => {
  validate({ gaps: [1], signs: '' })
  validate({ gaps: [Number.MAX_SAFE_INTEGER - 3, 1, 1, 1], signs: '?VM' })
})

test('invalid marks, inconsistent lengths and unsafe coordinates are rejected', () => {
  const invalid = [
    null, { gaps: [1, 1], signs: ['M'] }, { gaps: '11', signs: 'M' },
    { gaps: [1, 1], signs: '\n' }, { gaps: [1, 1], signs: 'm' },
    { gaps: [], signs: '' }, { gaps: [1], signs: '?' }, { gaps: Array(2), signs: '?' },
    { gaps: [Number.MAX_SAFE_INTEGER, 1], signs: 'V' },
    ...[0, -2, 0.5, NaN, Infinity, 2**53, '1'].map(gap => ({ gaps: [gap], signs: '' })),
  ]
  for (const input of invalid) assert.throws(() => validate(input as Strip))
})
