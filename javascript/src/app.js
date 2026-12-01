import { Alarm, allPuzzles, puzzleNames, two, dateStr } from './models.js';
import { Tracker, achievementList, findAchievement } from './achievements.js';
import { loadAlarms, saveAlarms, loadTracker, saveTracker } from './storage.js';
import { mountPuzzle } from './puzzles.js';

export function createApp(root, { storage = root.ownerDocument.defaultView.localStorage, now = () => new Date(), random = Math.random } = {}) {
  const doc = root.ownerDocument;
  let alarms = [], tracker = new Tracker(), ringing = false, cleanupPuzzle = () => {}, session;
  let noticeTimer;
  function notify(text) {
    const notice = doc.querySelector('#notice');
    if (!notice) return;
    notice.textContent = text; clearTimeout(noticeTimer);
    noticeTimer = setTimeout(() => { notice.textContent = ''; }, 6000);
  }
  try { alarms = loadAlarms(storage); tracker = loadTracker(storage); }
  catch { notify('Saved data could not be loaded. Check that browser storage is available.'); }
  function persist(kind) {
    try { if (kind === 'alarms') saveAlarms(storage, alarms); else saveTracker(storage, tracker); }
    catch { notify('Changes could not be saved. Allow browser storage to keep your alarms and stats.'); }
  }
  function el(tag, text = '', className = '') {
    const node = doc.createElement(tag); node.textContent = text; node.className = className; return node;
  }
  function button(text, action, className = '') {
    const b = el('button', text, className); b.type = 'button'; b.onclick = action; return b;
  }
  function screen(title, back = false) {
    cleanupPuzzle(); cleanupPuzzle = () => {};
    root.replaceChildren(); root.className = ringing ? 'ringing' : '';
    const header = el('header', '', 'app-header');
    if (back) header.append(button('Back', home, 'text-button'));
    const h = el('h1', title); h.tabIndex = -1; header.append(h); root.append(header);
    h.focus(); return header;
  }
  function home() {
    if (ringing) return;
    const header = screen('Alarm Check');
    header.append(button('Achievements', achievements, 'text-button'));
    const body = el('section', '', 'alarm-list');
    if (!alarms.length) {
      const empty = el('div', '', 'empty');
      empty.append(el('h2', 'A little challenge. A better morning.'), el('p', 'No alarms yet. Tap + to add one.'));
      body.append(empty);
    }
    for (const alarm of alarms) {
      const row = el('article', '', `alarm-row${alarm.enabled ? '' : ' off'}`);
      const edit = button('', () => editor(alarm), 'alarm-edit'); edit.setAttribute('aria-label', 'Edit alarm');
      edit.append(el('span', alarm.timeText(), 'alarm-time'));
      if (alarm.label) edit.append(el('span', alarm.label, 'alarm-label'));
      edit.append(el('span', alarm.puzzles.map(p => puzzleNames[p]).join(', '), 'alarm-puzzles'));
      const controls = el('div', '', 'alarm-controls');
      const play = button('Test', () => ring(alarm), 'text-button'); play.setAttribute('aria-label', 'Test alarm now');
      const toggle = button(alarm.enabled ? 'On' : 'Off', () => {
        alarm.enabled = !alarm.enabled; persist('alarms'); home();
      }, 'toggle');
      toggle.setAttribute('role', 'switch'); toggle.setAttribute('aria-checked', String(alarm.enabled));
      toggle.setAttribute('aria-label', `Enable alarm at ${alarm.timeText()}`);
      function remove() { alarms = alarms.filter(a => a !== alarm); persist('alarms'); home(); }
      const del = button('Delete', remove, 'delete-button'); del.setAttribute('aria-label', 'Delete alarm');
      controls.append(play, toggle, del); row.append(edit, controls);
      let startX, startY;
      row.addEventListener('touchstart', e => { startX = e.touches[0].clientX; startY = e.touches[0].clientY; }, { passive: true });
      row.addEventListener('touchend', e => {
        const touch = e.changedTouches[0];
        if (startX - touch.clientX > 90 && Math.abs(startY - touch.clientY) < 50) remove();
      });
      body.append(row);
    }
    root.append(body, button('+ Add alarm', () => editor(), 'primary add-alarm'));
    root.lastChild.setAttribute('aria-label', 'Add alarm');
    root.append(el('p', 'Keep this page open. Alarms cannot reliably ring in a closed or sleeping browser.', 'browser-note'));
  }
  function editor(old) {
    screen(old ? 'Edit Alarm' : 'New Alarm', true);
    const form = el('form', '', 'editor');
    const timeLabel = el('label', 'Time'); timeLabel.htmlFor = 'alarm-time';
    const time = el('input'); time.type = 'time'; time.name = 'time'; time.id = 'alarm-time'; time.required = true;
    const d = now(); time.value = `${two(old?.hour ?? d.getHours())}:${two(old?.minute ?? d.getMinutes())}`;
    const labelText = el('label', 'Label (optional)'); labelText.htmlFor = 'alarm-label';
    const label = el('input'); label.name = 'label'; label.id = 'alarm-label'; label.value = old?.label ?? ''; label.maxLength = 200;
    const fieldset = el('fieldset'); fieldset.append(el('legend', 'Puzzles to turn it off'));
    for (const p of allPuzzles) {
      const option = el('label', '', 'puzzle-option');
      const input = el('input'); input.type = 'checkbox'; input.name = 'puzzles'; input.value = p;
      input.checked = (old?.puzzles ?? ['binary']).includes(p);
      option.append(input, doc.createTextNode(puzzleNames[p])); fieldset.append(option);
    }
    const error = el('p', '', 'error'); error.setAttribute('role', 'alert');
    const save = el('button', 'Save', 'primary'); save.type = 'submit';
    form.append(timeLabel, time, labelText, label, fieldset, error, save);
    form.onsubmit = event => {
      event.preventDefault();
      const puzzles = allPuzzles.filter(p => form.querySelector(`[value="${p}"]`).checked);
      if (!puzzles.length) { error.textContent = 'Pick at least one puzzle'; return; }
      if (!/^\d{2}:\d{2}$/.test(time.value)) { error.textContent = 'Choose a valid time'; return; }
      const [hour, minute] = time.value.split(':').map(Number);
      const alarm = new Alarm({ id: old?.id ?? Date.now(), hour, minute, label: label.value.trim(), puzzles, enabled: old?.enabled ?? true });
      if (old) alarms[alarms.indexOf(old)] = alarm; else alarms.push(alarm);
      alarms.sort((a, b) => a.hour * 60 + a.minute - b.hour * 60 - b.minute);
      persist('alarms'); home();
    };
    root.append(form);
  }
  function achievements() {
    screen('Achievements', true);
    const stats = el('section', '', 'stats');
    stats.append(el('h2', `${Object.keys(tracker.unlocked).length}/10 unlocked`));
    stats.append(el('p', `Puzzles solved: ${tracker.puzzlesDone} · Alarms done: ${tracker.alarmsDone}`));
    stats.append(el('p', `Mistakes: ${tracker.mistakes} · Streak: ${tracker.streak} days`)); root.append(stats);
    const list = el('ul', '', 'achievement-list');
    for (const a of achievementList) {
      const unlocked = tracker.unlocked[a.id];
      const item = el('li', '', unlocked ? 'earned' : 'locked');
      const icon = el('span', a.icon, 'achievement-icon'); icon.setAttribute('aria-hidden', 'true');
      const text = el('div'); text.append(el('h3', a.name), el('p', a.desc), el('small', unlocked ? `Earned ${unlocked}` : 'Locked'));
      item.append(icon, text); list.append(item);
    }
    root.append(list);
  }
  function got(ids) {
    session.newOnes.push(...ids);
    if (ids.length) notify(ids.map(id => `Achievement: ${findAchievement(id).name}`).join(' · '));
    persist('tracker');
  }
  function ring(alarm) {
    if (ringing) return;
    ringing = true; session = { alarm, index: 0, mistakes: 0, start: now(), newOnes: [] }; puzzleScreen();
  }
  function puzzleScreen() {
    const { alarm, index } = session;
    screen('⏰ WAKE UP!');
    root.append(el('p', `${alarm.timeText()} ${alarm.label}`, 'ring-label'));
    root.append(el('h2', `Puzzle ${index + 1} of ${alarm.puzzles.length}: ${puzzleNames[alarm.puzzles[index]]}`, 'puzzle-heading'));
    const puzzle = el('section', '', 'puzzle'); root.append(puzzle);
    cleanupPuzzle = mountPuzzle(puzzle, alarm.puzzles[index], {
      random,
      onMistake: () => { session.mistakes++; got(tracker.mistakeMade(now())); },
      onSolved: () => {
        got(tracker.puzzleSolved(alarm.puzzles[index], now()));
        if (index < alarm.puzzles.length - 1) { session.index++; puzzleScreen(); return; }
        session.took = now() - session.start;
        got(tracker.alarmFinished({ mistakesThisAlarm: session.mistakes, took: session.took, now: now() }));
        done();
      },
    });
    root.append(button('Emergency dismiss', emergency, 'emergency text-button'));
  }
  function emergency() {
    if (root.querySelector('[role="alertdialog"]')) return;
    const overlay = el('div', '', 'dialog-overlay');
    const dialog = el('section', '', 'dialog'); dialog.setAttribute('role', 'alertdialog'); dialog.setAttribute('aria-modal', 'true');
    dialog.setAttribute('aria-labelledby', 'dismiss-title'); dialog.setAttribute('aria-describedby', 'dismiss-description');
    const title = el('h2', 'Emergency dismiss?'); title.id = 'dismiss-title';
    const description = el('p', "This turns the alarm off but won't count it."); description.id = 'dismiss-description';
    const cancel = button('Cancel', () => { overlay.remove(); root.querySelector('.emergency')?.focus(); }, 'text-button');
    const dismiss = button('Dismiss', () => { ringing = false; home(); }, 'primary');
    dialog.append(title, description, cancel, dismiss); overlay.append(dialog); root.append(overlay); cancel.focus();
    overlay.onkeydown = e => {
      if (e.key === 'Escape') { e.preventDefault(); cancel.click(); }
      if (e.key === 'Tab') { e.preventDefault(); (doc.activeElement === cancel ? dismiss : cancel).focus(); }
    };
  }
  function done() {
    screen("☀️ You're up!");
    const summary = el('section', '', 'done');
    const seconds = Math.floor(session.took / 1000);
    summary.append(el('p', `Took ${Math.floor(seconds / 60)}m ${seconds % 60}s`), el('p', `Mistakes: ${session.mistakes}`));
    if (session.newOnes.length) {
      summary.append(el('h2', 'New achievements:'));
      for (const id of session.newOnes) { const a = findAchievement(id); summary.append(el('p', `${a.icon} ${a.name}`)); }
    }
    summary.append(button('Done', () => { ringing = false; home(); }, 'primary')); root.append(summary);
  }
  function checkAlarms() {
    if (ringing) return;
    const time = now();
    for (const alarm of alarms) {
      if (alarm.shouldRing(time)) { alarm.lastRang = dateStr(time); persist('alarms'); ring(alarm); return; }
    }
  }
  home();
  const interval = setInterval(checkAlarms, 5000);
  return {
    get alarms() { return alarms; }, get tracker() { return tracker; }, get ringing() { return ringing; },
    checkAlarms,
    dispose() { clearInterval(interval); clearTimeout(noticeTimer); cleanupPuzzle(); },
  };
}
