import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as logic from '../src/puzzle-logic.js';
import { Alarm } from '../src/models.js';
import { Tracker } from '../src/achievements.js';

const day1 = new Date(2026, 10, 20, 7);
const finish = (t, now = day1) => t.alarmFinished({ mistakesThisAlarm: 1, took: 600000, now });

test('binary checks decimal answers, whitespace, and invalid input', () => {
  for (const [answer, expected] of [['10', true], [' 10 ', true], ['9', false], ['abc', false], ['10junk', false], ['', false]]) {
    assert.equal(logic.checkBinary('1010', answer), expected);
  }
  assert.equal(logic.checkBinary('11111', '31'), true);
});
test('random binary has right length and starts with 1', () => {
  for (let i = 0; i < 20; i++) assert.match(logic.randomBinary(Math.random, 5), /^1[01]{4}$/);
});
test('simon accepts partial taps but does not finish early', () => {
  assert.equal(logic.simonOk([0, 2, 1, 3], []), true);
  assert.equal(logic.simonOk([0, 2, 1, 3], [0, 2]), true);
  assert.equal(logic.simonDone([0, 2, 1, 3], [0, 2]), false);
});
test('simon rejects a wrong tap', () => assert.equal(logic.simonOk([0, 2, 1, 3], [0, 1]), false));
test('simon finishes only the exact sequence', () => {
  assert.equal(logic.simonDone([0, 2, 1, 3], [0, 2, 1, 3]), true);
  assert.equal(logic.simonOk([0, 2, 1, 3], [0, 2, 1, 3, 0]), false);
});
test('memory deck contains every card twice', () => {
  const deck = logic.makeDeck(Math.random, 6);
  assert.equal(deck.length, 12);
  for (let i = 0; i < 6; i++) assert.equal(deck.filter(x => x === i).length, 2);
});
test('memory matches distinct cards only', () => {
  assert.equal(logic.isMatch([0, 1, 0, 1], 0, 2), true);
  assert.equal(logic.isMatch([0, 1, 0, 1], 0, 1), false);
  assert.equal(logic.isMatch([0, 1, 0, 1], 0, 0), false);
});
test('odd round has exactly one different item and checks the index', () => {
  const round = logic.makeOddRound(Math.random, 16);
  assert.equal(round.items.length, 16);
  assert.equal(round.items.filter(x => x === round.items[round.oddIndex]).length, 1);
  assert.equal(logic.checkOdd(round, round.oddIndex), true);
  assert.equal(logic.checkOdd(round, (round.oddIndex + 1) % 16), false);
});
test('solving a puzzle unlocks its achievement once', () => {
  const t = new Tracker();
  assert.deepEqual(t.puzzleSolved('binary', day1), ['brain_power']);
  assert.deepEqual(t.puzzleSolved('binary', day1), []);
  assert.equal(t.puzzlesDone, 2);
  assert.equal(t.unlocked.brain_power, '2026-11-20');
});
test('first mistake unlocks only once', () => {
  const t = new Tracker();
  assert.deepEqual(t.mistakeMade(day1), ['first_mistake']);
  assert.deepEqual(t.mistakeMade(day1), []);
  assert.equal(t.mistakes, 2);
});
test('fast alarm without mistakes earns early bird and perfect run', () => {
  assert.deepEqual(new Tracker().alarmFinished({ mistakesThisAlarm: 0, took: 120000, now: day1 }), ['early_bird', 'perfect_run']);
});
test('slow alarm with mistakes earns nothing', () => {
  const t = new Tracker();
  assert.deepEqual(finish(t), []);
  assert.equal(t.alarmsDone, 1);
});
test('consecutive days unlock consistency and gaps reset streak', () => {
  const t = new Tracker();
  finish(t); finish(t, new Date(2026, 10, 21, 7));
  assert.equal(t.streak, 2);
  assert.equal('consistency' in t.unlocked, false);
  finish(t, new Date(2026, 10, 22, 7));
  assert.equal(t.streak, 3);
  assert.equal('consistency' in t.unlocked, true);
  finish(t, new Date(2026, 10, 25, 7));
  assert.equal(t.streak, 1);
});
test('two alarms on the same day do not double the streak', () => {
  const t = new Tracker(); finish(t); finish(t);
  assert.equal(t.streak, 1);
});
test('veteran and warrior unlock at 25 puzzles and 10 alarms', () => {
  const t = new Tracker();
  for (let i = 0; i < 24; i++) t.puzzleSolved('odd', day1);
  assert.equal('puzzle_veteran' in t.unlocked, false);
  assert.deepEqual(t.puzzleSolved('odd', day1), ['puzzle_veteran']);
  for (let i = 0; i < 10; i++) finish(t);
  assert.equal('wake_up_warrior' in t.unlocked, true);
});
test('tracker saves and loads stats and achievements', () => {
  const t = new Tracker(); t.puzzleSolved('simon', day1); t.mistakeMade(day1);
  const copy = new Tracker(JSON.parse(JSON.stringify(t)));
  assert.equal(copy.puzzlesDone, 1);
  assert.equal(copy.mistakes, 1);
  assert.deepEqual(copy.unlocked, { simon_champion: '2026-11-20', first_mistake: '2026-11-20' });
});
test('alarm formats midnight and afternoon', () => {
  assert.equal(new Alarm({ id: 1, hour: 0, minute: 5 }).timeText(), '12:05 AM');
  assert.equal(new Alarm({ id: 1, hour: 13, minute: 30 }).timeText(), '1:30 PM');
});
test('alarm rings only once at the right minute when enabled', () => {
  const a = new Alarm({ id: 1, hour: 7, minute: 0 });
  assert.equal(a.shouldRing(day1), true);
  assert.equal(a.shouldRing(new Date(2026, 10, 20, 7, 1)), false);
  a.lastRang = '2026-11-20';
  assert.equal(a.shouldRing(day1), false);
  a.enabled = false;
  assert.equal(a.shouldRing(new Date(2026, 10, 21, 7)), false);
});
test('alarm saves and loads its settings', () => {
  const a = new Alarm(JSON.parse(JSON.stringify(new Alarm({ id: 5, hour: 6, minute: 45, label: 'class', puzzles: ['simon', 'odd'] }))));
  assert.equal(a.timeText(), '6:45 AM');
  assert.equal(a.label, 'class');
  assert.deepEqual(a.puzzles, ['simon', 'odd']);
});
test('early bird excludes the five minute boundary', () => {
  assert.deepEqual(new Tracker().alarmFinished({ mistakesThisAlarm: 1, took: 300000, now: day1 }), []);
});
