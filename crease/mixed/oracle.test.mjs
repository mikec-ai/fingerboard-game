import assert from 'node:assert/strict'
import test from 'node:test'
import { possible, replay } from './oracle.mjs'

const move = (at, left, sense) => ({at, left, sense})
const yes = (...moves) => ({foldable: true, moves})
const prefix = (...moves) => ({foldable: false, moves})

test('invalid mixed strips and malformed certificates fail before replay', () => {
  for (const bad of [
    {gaps: [], signs: ''}, {gaps: [1], signs: 'M'}, {gaps: [1,1], signs: 'X'},
    {gaps: [0], signs: ''}, {gaps: [1.5], signs: ''},
    {gaps: [Number.MAX_SAFE_INTEGER, 1], signs: 'V'}
  ]) {
    assert.throws(() => possible(bad))
    assert.throws(() => replay(bad, prefix()))
  }
  const one = {gaps: [3,3], signs: '?'}
  for (const bad of [
    {}, {foldable: 'true', moves: []}, {foldable: true}, yes(null),
    yes(move(1, true, '?')), yes(move(1, 1, 'M')), yes(move(3, true, 'V'))
  ]) assert.throws(() => replay(one, bad))
})

test('empty strips and unequal panels permit a nonunit final span', () => {
  assert.equal(possible({gaps: [7], signs: ''}), true)
  assert.ok(replay({gaps: [7], signs: ''}, yes()))
  const strip = {gaps: [1,2,3], signs: 'MV'}
  const a = move(1,true,'M'), b = move(2,true,'V')
  assert.equal(possible(strip), true)
  assert.ok(replay(strip, yes(a,b)))
  assert.throws(() => replay(strip, yes(a)), /Unfinished/)
  assert.throws(() => replay(strip, prefix(a,a)), /unavailable/)
  assert.throws(() => replay(strip, yes(move(1,false,'M'),b)), /longer/)
})

test('coincident straight marks take a common world direction', () => {
  const strip = {gaps: [1,1,1,1], signs: 'M??'}
  const center = move(2,true,'V')
  assert.ok(replay(strip, yes(center, move(3,true,'V'))))
  assert.throws(() => replay(strip, yes(center, move(3,true,'M'))), /Wrong/)
  // With a right fold on the exact half, hinge 1 is still face up.
  assert.ok(replay(strip, yes(move(2,false,'M'), move(1,true,'M'))))
  const conflict = {...strip, signs: 'M?M'}
  assert.throws(() => replay(conflict, yes(center, move(3,true,'V'))), /conflicting/)
  assert.equal(possible(conflict), true) // Other first moves work.
  assert.ok(replay(conflict, prefix(center))) // Says nothing about infeasibility.
})

test('a hinge cannot split the open interior of another panel', () => {
  const strip = {gaps: [2,1,2], signs: '??'}
  assert.equal(possible(strip), false)
  assert.ok(replay(strip, prefix(move(1,true,'M'))))
  assert.throws(() => replay(strip, prefix(move(1,true,'M'), move(2,true,'M'))), /unavailable/)
})

test('unknown marks may resolve either way, but cannot repair fixed conflicts', () => {
  const gaps = [2,1,1,2]
  assert.equal(possible({gaps, signs:'M?M'}), false)
  for (const signs of ['M?V', 'M??', '??V']) {
    assert.equal(possible({gaps, signs}), true)
    assert.ok(replay({gaps, signs}, yes(move(2,true,'M'),move(3,true,'V'))))
  }
})

test('safe integer lengths remain exact even at the upper end of the sheet', () => {
  const strip = {gaps: [Number.MAX_SAFE_INTEGER-3, 2, 1], signs: 'VM'}
  assert.equal(possible(strip), true)
  assert.ok(replay(strip, yes(move(2,false,'M'),move(1,false,'V'))))
})
