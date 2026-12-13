import assert from 'node:assert/strict';
import { test } from 'node:test';
import { nextRealm } from '../src/watch/realms/path.ts';
import { residentsFor } from '../src/watch/realms/society.ts';
import { duty, type Duty, type Department } from '../src/watch/world/duties.ts';
import { hourvaleSociety } from '../src/watch/world/society.ts';

const links = new Set<Department>(['spring', 'gears', 'balance', 'dial', 'chime']);

function checkRoster(roles: Duty[]) {
  assert.equal(new Set(roles.map((role) => role.title)).size, roles.length);
  assert.deepEqual(new Set(roles.map((role) => role.section)), links);
  for (const role of roles) {
    assert.ok(role.title.length > 0 && role.title.length <= 16, role.title);
    assert.ok(role.task.length > 0 && role.task.length <= 32, role.task);
    assert.match(role.detail, /^[^.?!]+\.$/);
  }
}

test('Every Hourvale keeper has an individual trade and a link to a working part', () => {
  const keepers = hourvaleSociety.residents;
  const roles = keepers.map(({ name }, i) => duty(name, i, false));
  checkRoster(roles);
  for (const section of links) assert.equal(roles.filter((role) => role.section === section).length, 6);
  assert.equal(new Set(roles.map((role) => role.task)).size, keepers.length);
  assert.equal(new Set(roles.map((role) => role.detail)).size, keepers.length);
  for (const [i, { name }] of keepers.entries()) {
    assert.deepEqual(duty(name, keepers.length - i - 1, false), roles[i]);
  }
  assert.equal(duty('Alma', 0, false).section, 'spring');
  assert.equal(duty('Rosa', 8, false).section, 'chime');
});

test('All departments have a keeper in every first and second generation watch', () => {
  const sizes = new Set<number>();
  for (const index of hourvaleSociety.residents.keys()) {
    const parent = nextRealm(undefined, index);
    const children = Array.from({ length: parent.count }, (_, i) => nextRealm(parent, i));
    for (const realm of [parent, ...children]) {
      const names = residentsFor(realm.theme, realm.seed, realm.count);
      sizes.add(names.length);
      checkRoster(names.map((name, i) => duty(name, i, true)));
    }
  }
  assert.deepEqual(sizes, new Set([6, 7, 8, 9]));
});
