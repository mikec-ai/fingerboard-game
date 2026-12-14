import test from 'node:test'
import assert from 'node:assert/strict'
import { assignments } from './assignments.ts'

test('indirect conflicts through unknown marks appear and clear on a single edit', () => {
  const editor = assignments([3,1,1,2,2,1,1,3])
  assert.equal(editor.exponent(),3)
  editor.set(1,'M')
  assert.equal(editor.exponent(),2)
  editor.set(3,'M')
  assert.equal(editor.exponent(),null)
  editor.set(3,'V')
  assert.equal(editor.exponent(),2)
  editor.set(1,'?')
  assert.equal(editor.exponent(),2)
  editor.set(3,'?')
  assert.equal(editor.exponent(),3)
  assert.throws(() => editor.set(0,'?'))
  assert.throws(() => editor.set(3,'X'))
  assert.equal(assignments([2,1,2]).exponent(),null)
  assert.equal(assignments([1]).exponent(),0)
})

test('one extra pin per unforced group works with exact large widths', () => {
  const h = 1n << 512n
  const editor = assignments([h+1n,h,h,h+1n])
  assert.deepEqual(editor.minimumPins(),[2,3])
  editor.set(1,'M')
  assert.deepEqual(editor.minimumPins(),[2])
  editor.set(2,'V')
  assert.deepEqual(editor.minimumPins(),[])
  editor.set(3,'M')
  assert.equal(editor.minimumPins(),null)
  editor.set(1,'?')
  assert.deepEqual(editor.minimumPins(),[])
  assert.equal(assignments([2,1,2]).minimumPins(),null)
  assert.deepEqual(assignments([1]).minimumPins(),[])
})
