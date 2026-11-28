import 'dart:math';

// ---- Binary Decoder ----

String randomBinary(Random r, int bits) {
  var s = '1'; // start with 1 so it's actually that many bits
  for (var i = 1; i < bits; i++) {
    s += r.nextBool() ? '1' : '0';
  }
  return s;
}

bool checkBinary(String binary, String answer) {
  return int.tryParse(answer.trim()) == int.parse(binary, radix: 2);
}

// ---- Simon Says ----

List<int> makeSequence(Random r, int length) =>
    List.generate(length, (_) => r.nextInt(4));

// checks if the taps so far match the start of the sequence
bool simonOk(List<int> seq, List<int> taps) {
  if (taps.length > seq.length) return false;
  for (var i = 0; i < taps.length; i++) {
    if (taps[i] != seq[i]) return false;
  }
  return true;
}

bool simonDone(List<int> seq, List<int> taps) =>
    taps.length == seq.length && simonOk(seq, taps);

// ---- Memory Match ----

List<int> makeDeck(Random r, int pairs) {
  final deck = <int>[];
  for (var i = 0; i < pairs; i++) {
    deck.add(i);
    deck.add(i);
  }
  deck.shuffle(r);
  return deck;
}

bool isMatch(List<int> deck, int a, int b) => a != b && deck[a] == deck[b];

// ---- Odd One Out ----

const oddSets = [
  ['O', 'Q'],
  ['b', 'd'],
  ['E', 'F'],
  ['8', 'B'],
  ['M', 'N'],
  ['6', '9'],
  ['p', 'q'],
  ['🙂', '🙃'],
];

class OddRound {
  final List<String> items;
  final int oddIndex;
  OddRound(this.items, this.oddIndex);
}

OddRound makeOddRound(Random r, int count) {
  final pair = oddSets[r.nextInt(oddSets.length)];
  final odd = r.nextInt(count);
  final items = List.generate(count, (i) => i == odd ? pair[1] : pair[0]);
  return OddRound(items, odd);
}

bool checkOdd(OddRound round, int picked) => picked == round.oddIndex;
