const nextInt = (random, max) => Math.floor(random() * max);

export function randomBinary(random = Math.random, bits = 5) {
  return '1' + Array.from({ length: bits - 1 }, () => nextInt(random, 2)).join('');
}

export function checkBinary(binary, answer) {
  const text = answer.trim();
  return /^[+-]?\d+$/.test(text) && Number(text) === Number.parseInt(binary, 2);
}

export const makeSequence = (random = Math.random, length = 4) => Array.from({ length }, () => nextInt(random, 4));
export const simonOk = (seq, taps) => taps.length <= seq.length && taps.every((tap, i) => tap === seq[i]);
export const simonDone = (seq, taps) => taps.length === seq.length && simonOk(seq, taps);

export function makeDeck(random = Math.random, pairs = 6) {
  const deck = Array.from({ length: pairs * 2 }, (_, i) => Math.floor(i / 2));
  for (let i = deck.length - 1; i > 0; i--) {
    const j = nextInt(random, i + 1);
    [deck[i], deck[j]] = [deck[j], deck[i]];
  }
  return deck;
}

export const isMatch = (deck, a, b) => a !== b && deck[a] === deck[b];
const oddSets = [['O', 'Q'], ['b', 'd'], ['E', 'F'], ['8', 'B'], ['M', 'N'], ['6', '9'], ['p', 'q'], ['🙂', '🙃']];
export function makeOddRound(random = Math.random, count = 16) {
  const pair = oddSets[nextInt(random, oddSets.length)];
  const oddIndex = nextInt(random, count);
  return { items: Array.from({ length: count }, (_, i) => pair[i === oddIndex ? 1 : 0]), oddIndex };
}
export const checkOdd = (round, picked) => picked === round.oddIndex;
