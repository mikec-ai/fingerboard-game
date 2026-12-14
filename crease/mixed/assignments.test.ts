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
