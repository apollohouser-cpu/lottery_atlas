import test from 'node:test';
import assert from 'node:assert/strict';
import {checkPressArchive, latestActivityYear} from '../../tooling/new_york_activity_years.mjs';

const now = new Date('2027-01-01T07:00:00Z');
const records = (...years) => years.map(year => ({drawDate: year + '-01-01'}));
test('coverage advances only with verified activity', () => {
  const rows = records(2024, 2025, 2026);
  assert.equal(latestActivityYear(rows, '2026-01-01', now), 2026);
  assert.equal(latestActivityYear(rows.concat(records(2027)), '2026-01-01', now), 2027);
  assert.throws(() => latestActivityYear(rows, '2027-01-01', now), /regressed/);
  assert.throws(() => latestActivityYear(rows, '2026-12-31', now), /regressed/);
});
test('missing years, invalid dates, stale and future years fail closed', () => {
  for (const rows of [records(2024, 2026), records(2024, 2025),
    records(2024, 2025, 2026, 2027, 2028), records(2024, 2025, 2026, 'invalid'), []]) {
    assert.throws(() => latestActivityYear(rows, null, now));
  }
});

test('duplicate entries cannot substitute for a missing prior release', () => {
  const previous = [1, 2].map(id => ({sourceUrl: 'https://nylottery.ny.gov/press/' + id}));
  assert.throws(() => checkPressArchive(previous, [{nid: 1}, {nid: 1}]), /Missing prior/);
  checkPressArchive(previous, [{nid: '1'}, {nid: 2}, {nid: 3}]);
});
