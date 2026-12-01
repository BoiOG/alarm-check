import { test } from 'node:test';
import assert from 'node:assert/strict';
import { JSDOM } from 'jsdom';
import { createApp } from '../src/app.js';

function setup(t, options = {}) {
  const dom = new JSDOM('<main id="app"></main><div id="notice" role="status"></div>', { url: 'http://localhost' });
  const root = dom.window.document.querySelector('#app');
  const app = createApp(root, { storage: dom.window.localStorage, random: () => 0.1, ...options });
  t.after(() => { app.dispose(); dom.window.close(); });
  const click = text => {
    const button = [...root.querySelectorAll('button')].find(b => b.textContent.trim() === text || b.getAttribute('aria-label') === text);
    assert.ok(button, `Button not found: ${text}`); button.click();
  };
  const save = () => root.querySelector('form').dispatchEvent(new dom.window.Event('submit', { bubbles: true, cancelable: true }));
  return { app, root, dom, click, save };
}

test('home starts empty and opens achievements', t => {
  const { root, click } = setup(t);
  assert.match(root.textContent, /No alarms yet/);
  click('Achievements');
  assert.match(root.textContent, /Early Bird/);
  assert.match(root.textContent, /0\/10 unlocked/);
});
test('adding an alarm shows it on home and persists it', t => {
  const { root, dom, click, save } = setup(t);
  click('Add alarm');
  root.querySelector('[name="label"]').value = 'gym';
  root.querySelector('[name="time"]').value = '06:45';
  save();
  assert.match(root.textContent, /gym/);
  assert.match(root.textContent, /6:45 AM/);
  assert.match(root.textContent, /Binary Decoder/);
  assert.equal(JSON.parse(dom.window.localStorage.getItem('alarms'))[0].label, 'gym');
});
test('binary puzzle accepts wrong then right and counts a completed alarm', t => {
  const { root, app, click, save } = setup(t);
  click('Add alarm'); save(); click('Test alarm now');
  root.querySelector('[name="answer"]').value = '17'; save();
  assert.match(root.textContent, /Nope, try again/);
  root.querySelector('[name="answer"]').value = '16'; save();
  assert.match(root.textContent, /You're up!/);
  assert.match(root.textContent, /Mistakes: 1/);
  assert.equal(app.tracker.alarmsDone, 1);
  assert.equal(app.tracker.puzzlesDone, 1);
});
test('editing, disabling and deleting an alarm persist changes', t => {
  const { root, dom, click, save } = setup(t);
  click('Add alarm'); save(); click('Edit alarm');
  root.querySelector('[name="label"]').value = 'work'; save();
  const toggle = root.querySelector('[role="switch"]'); toggle.click();
  assert.equal(JSON.parse(dom.window.localStorage.getItem('alarms'))[0].enabled, false);
  click('Delete alarm');
  assert.match(root.textContent, /No alarms yet/);
  assert.deepEqual(JSON.parse(dom.window.localStorage.getItem('alarms')), []);
});
test('saving requires at least one puzzle', t => {
  const { root, click, save } = setup(t);
  click('Add alarm'); root.querySelector('[value="binary"]').checked = false; save();
  assert.match(root.textContent, /Pick at least one puzzle/);
  assert.ok(root.querySelector('form'));
});
test('emergency dismiss confirms and does not count a completed alarm', t => {
  const { root, app, click, save } = setup(t);
  click('Add alarm'); save(); click('Test alarm now'); click('Emergency dismiss');
  assert.match(root.textContent, /won't count it/); click('Cancel');
  assert.match(root.textContent, /WAKE UP/); click('Emergency dismiss'); click('Dismiss');
  assert.equal(app.tracker.alarmsDone, 0);
  assert.match(root.textContent, /Alarm Check/);
});
test('scheduled alarms trigger once and reload saved data', t => {
  const { app, dom, click, save } = setup(t, { now: () => new Date(2026, 10, 20, 7) });
  click('Add alarm'); save(); app.checkAlarms();
  assert.equal(app.alarms[0].lastRang, '2026-11-20');
  click('Emergency dismiss'); click('Dismiss'); app.checkAlarms();
  assert.equal(app.ringing, false);
  const root2 = dom.window.document.createElement('main');
  const other = createApp(root2, { storage: dom.window.localStorage });
  assert.equal(other.alarms.length, 1);
  assert.equal(other.alarms[0].lastRang, '2026-11-20'); other.dispose();
});
test('odd one out takes three rounds and records wrong picks', t => {
  const { root, app, click, save } = setup(t);
  click('Add alarm'); root.querySelector('[value="binary"]').checked = false;
  root.querySelector('[value="odd"]').checked = true; save(); click('Test alarm now');
  root.querySelectorAll('.odd-grid button')[0].click();
  assert.equal(app.tracker.mistakes, 1);
  for (let i = 0; i < 3; i++) root.querySelectorAll('.odd-grid button')[1].click();
  assert.match(root.textContent, /You're up!/);
  assert.equal(app.tracker.puzzlesDone, 1);
});
test('memory finishes all pairs without penalizing mismatches', async t => {
  const { root, app, click, save } = setup(t);
  click('Add alarm'); root.querySelector('[value="binary"]').checked = false;
  root.querySelector('[value="memory"]').checked = true; save(); click('Test alarm now');
  // With a constant random source this Fisher-Yates deck is [4,1,1,2,2,3,3,4,0,5,5,0].
  for (const pair of [[0,7], [1,2], [3,4], [5,6], [8,11], [9,10]]) {
    for (const i of pair) root.querySelectorAll('.memory-grid button')[i].click();
  }
  assert.match(root.textContent, /You're up!/);
  assert.equal(app.tracker.mistakes, 0);
});
test('labels are rendered as text rather than executable markup', t => {
  const { root, click, save } = setup(t);
  click('Add alarm'); root.querySelector('[name="label"]').value = '<img src=x onerror=alert(1)>'; save();
  assert.equal(root.querySelector('img'), null);
  assert.match(root.textContent, /<img/);
});

test('simon ignores playback taps, retries mistakes, then completes', t => {
  t.mock.timers.enable({ apis: ['setTimeout', 'setInterval'] });
  const { root, app, click, save } = setup(t);
  click('Add alarm'); root.querySelector('[value="binary"]').checked = false;
  root.querySelector('[value="simon"]').checked = true; save(); click('Test alarm now');
  root.querySelectorAll('.simon-pad')[1].click();
  assert.equal(app.tracker.mistakes, 0);
  t.mock.timers.tick(4100);
  root.querySelectorAll('.simon-pad')[1].click();
  assert.equal(app.tracker.mistakes, 1);
  root.querySelectorAll('.simon-pad')[1].click();
  assert.equal(app.tracker.mistakes, 1);
  t.mock.timers.tick(800); t.mock.timers.tick(4100);
  for (let i = 0; i < 4; i++) root.querySelectorAll('.simon-pad')[0].click();
  assert.match(root.textContent, /You're up!/);
  assert.equal(app.tracker.unlocked.simon_champion?.length, 10);
});

test('memory mismatches hide after a delay without counting mistakes', t => {
  t.mock.timers.enable({ apis: ['setTimeout', 'setInterval'] });
  const { root, app, click, save } = setup(t);
  click('Add alarm'); root.querySelector('[value="binary"]').checked = false;
  root.querySelector('[value="memory"]').checked = true; save(); click('Test alarm now');
  const cards = root.querySelectorAll('.memory-card');
  cards[0].click(); cards[1].click();
  assert.notEqual(cards[0].textContent, '?');
  assert.notEqual(cards[1].textContent, '?');
  assert.equal(app.tracker.mistakes, 0);
  t.mock.timers.tick(800);
  assert.equal(cards[0].textContent, '?');
  assert.equal(cards[1].textContent, '?');
  assert.equal(cards[0].disabled, false);
});

test('multi-puzzle alarms finish only after every selected puzzle', t => {
  const { root, app, click, save } = setup(t);
  click('Add alarm'); root.querySelector('[value="odd"]').checked = true; save(); click('Test alarm now');
  root.querySelector('[name="answer"]').value = '16'; save();
  assert.match(root.textContent, /Puzzle 2 of 2: Odd One Out/);
  assert.equal(app.tracker.alarmsDone, 0);
  for (let i = 0; i < 3; i++) root.querySelectorAll('.odd-grid button')[1].click();
  assert.equal(app.tracker.alarmsDone, 1);
  assert.equal(app.tracker.puzzlesDone, 2);
  click('Done'); assert.match(root.textContent, /Alarm Check/);
});

test('dismissing simon cancels its pending playback work', t => {
  t.mock.timers.enable({ apis: ['setTimeout', 'setInterval'] });
  const { root, app, click, save } = setup(t, { now: () => new Date(2026, 10, 20, 7) });
  click('Add alarm'); root.querySelector('[value="binary"]').checked = false;
  root.querySelector('[name="time"]').value = '08:00';
  root.querySelector('[value="simon"]').checked = true; save(); click('Test alarm now');
  click('Emergency dismiss'); click('Dismiss');
  t.mock.timers.tick(5000);
  assert.match(root.textContent, /Alarm Check/);
  assert.equal(root.querySelector('.simon-grid'), null);
  assert.equal(app.tracker.puzzlesDone, 0);
});
