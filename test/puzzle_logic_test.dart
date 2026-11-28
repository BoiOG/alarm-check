import 'dart:math';

import 'package:alarm_check/puzzle_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('binary', () {
    test('checks the answer', () {
      expect(checkBinary('1010', '10'), true);
      expect(checkBinary('1010', ' 10 '), true);
      expect(checkBinary('1010', '9'), false);
      expect(checkBinary('1010', 'abc'), false);
      expect(checkBinary('11111', '31'), true);
    });

    test('random binary has right length and starts with 1', () {
      final r = Random(1);
      for (var i = 0; i < 20; i++) {
        final b = randomBinary(r, 5);
        expect(b.length, 5);
        expect(b[0], '1');
      }
    });
  });

  group('simon', () {
    final seq = [0, 2, 1, 3];

    test('partial taps are ok', () {
      expect(simonOk(seq, []), true);
      expect(simonOk(seq, [0, 2]), true);
      expect(simonDone(seq, [0, 2]), false);
    });

    test('wrong tap fails', () {
      expect(simonOk(seq, [0, 1]), false);
    });

    test('full sequence is done', () {
      expect(simonDone(seq, [0, 2, 1, 3]), true);
      expect(simonOk(seq, [0, 2, 1, 3, 0]), false);
    });
  });

  group('memory', () {
    test('deck has every card twice', () {
      final deck = makeDeck(Random(2), 6);
      expect(deck.length, 12);
      for (var i = 0; i < 6; i++) {
        expect(deck.where((c) => c == i).length, 2);
      }
    });

    test('matching', () {
      final deck = [0, 1, 0, 1];
      expect(isMatch(deck, 0, 2), true);
      expect(isMatch(deck, 0, 1), false);
      expect(isMatch(deck, 0, 0), false); // same card doesn't count
    });
  });

  group('odd one out', () {
    test('only one item is different', () {
      final round = makeOddRound(Random(3), 16);
      expect(round.items.length, 16);
      final odd = round.items[round.oddIndex];
      expect(round.items.where((x) => x == odd).length, 1);
      expect(checkOdd(round, round.oddIndex), true);
      expect(checkOdd(round, (round.oddIndex + 1) % 16), false);
    });
  });
}
