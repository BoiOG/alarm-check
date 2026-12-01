import { randomBinary, checkBinary, makeSequence, simonOk, simonDone, makeDeck, isMatch, makeOddRound, checkOdd } from './puzzle-logic.js';

// Each puzzle returns a cleanup function so delayed work cannot outlive its screen.
export function mountPuzzle(root, type, { onSolved, onMistake, random = Math.random }) {
  const doc = root.ownerDocument;
  let active = true;
  const timers = new Set();
  function later(fn, ms) {
    const timer = setTimeout(() => { timers.delete(timer); if (active) fn(); }, ms);
    timers.add(timer);
  }
  function el(tag, text, className = '') {
    const node = doc.createElement(tag); node.textContent = text; node.className = className; return node;
  }
  function button(text, action, className) {
    const node = el('button', text, className); node.type = 'button'; node.onclick = action; return node;
  }
  const message = el('p', ''); message.setAttribute('role', 'status'); root.append(message);
  let completed = false;
  function solved() { if (!completed && active) { completed = true; onSolved(); } }

  if (type === 'simon') {
    const sequence = makeSequence(random, 4);
    const grid = el('div', '', 'simon-grid');
    const colors = ['Red', 'Green', 'Blue', 'Yellow'];
    let taps = [], showing = true;
    const buttons = colors.map((color, i) => {
      const b = button(String(i + 1), () => {
        if (showing || completed) return;
        taps.push(i);
        if (!simonOk(sequence, taps)) {
          showing = true; buttons.forEach(b => { b.disabled = true; });
          onMistake(); message.textContent = 'Wrong! Watch again'; later(play, 800);
        } else if (simonDone(sequence, taps)) solved();
        else message.textContent = `${taps.length} / ${sequence.length}`;
      }, `simon-pad pad-${i}`);
      b.setAttribute('aria-label', `${color}, ${i + 1}`); grid.append(b); return b;
    });
    root.append(grid);
    function play() {
      showing = true; taps = []; message.textContent = 'Watch the pattern...';
      buttons.forEach(b => { b.disabled = true; });
      sequence.forEach((value, i) => {
        later(() => { buttons[value].classList.add('lit'); buttons[value].setAttribute('aria-pressed', 'true'); }, 700 + i * 850);
        later(() => { buttons[value].classList.remove('lit'); buttons[value].setAttribute('aria-pressed', 'false'); }, 1300 + i * 850);
      });
      later(() => {
        showing = false; message.textContent = 'Your turn! Tap them in the same order';
        buttons.forEach(b => { b.disabled = false; });
      }, 700 + sequence.length * 850);
    }
    play();
  } else if (type === 'memory') {
    message.textContent = 'Find all the matching pairs';
    const symbols = ['🍎', '🐶', '⭐', '🚗', '🎈', '🌙'];
    const deck = makeDeck(random, 6), matched = new Set();
    let first = null, second = null, busy = false;
    const grid = el('div', '', 'memory-grid');
    const buttons = deck.map((card, i) => {
      const b = button('?', () => {
        if (busy || matched.has(i) || i === first || completed) return;
        if (first === null) { first = i; update(); return; }
        second = i;
        if (isMatch(deck, first, i)) {
          matched.add(first); matched.add(i); first = null; second = null; update();
          if (matched.size === deck.length) solved();
        } else {
          // Mismatches are part of memory play, not counted mistakes.
          busy = true; update();
          later(() => { first = null; second = null; busy = false; update(); }, 800);
        }
      }, 'memory-card');
      grid.append(b); return b;
    });
    function update() {
      buttons.forEach((b, i) => {
        const visible = matched.has(i) || i === first || i === second;
        b.textContent = visible ? symbols[deck[i]] : '?';
        b.setAttribute('aria-label', `Card ${i + 1}: ${visible ? symbols[deck[i]] : 'hidden'}`);
        b.classList.toggle('matched', matched.has(i)); b.disabled = matched.has(i) || busy;
      });
    }
    root.append(grid); update();
  } else if (type === 'odd') {
    let round = makeOddRound(random, 16), number = 1;
    const feedback = el('p', '', 'feedback'), grid = el('div', '', 'odd-grid');
    root.append(feedback, grid);
    function draw() {
      message.textContent = `Tap the one that is different (${number}/3)`; grid.replaceChildren();
      round.items.forEach((item, i) => grid.append(button(item, () => {
        if (completed) return;
        if (checkOdd(round, i)) {
          if (number === 3) { solved(); return; }
          number++; round = makeOddRound(random, 16); feedback.textContent = 'Nice!'; draw();
        } else { onMistake(); feedback.textContent = 'Not that one'; }
      })));
    }
    draw();
  } else {
    message.textContent = 'Convert this binary number to decimal';
    const binary = randomBinary(random, 5);
    const display = el('p', binary, 'binary-number'); display.id = 'binaryText';
    const form = el('form', '', 'binary-form');
    const label = el('label', 'Decimal answer'); label.htmlFor = 'binaryInput';
    const input = el('input', ''); input.name = 'answer'; input.id = 'binaryInput'; input.inputMode = 'numeric'; input.autocomplete = 'off';
    const check = el('button', 'Check', 'primary'); check.type = 'submit';
    form.append(label, input, check); root.append(display, form);
    form.onsubmit = event => {
      event.preventDefault(); if (completed) return;
      if (checkBinary(binary, input.value)) solved();
      else { onMistake(); input.value = ''; message.textContent = 'Nope, try again'; input.focus(); }
    };
  }
  return () => { active = false; timers.forEach(clearTimeout); timers.clear(); };
}
