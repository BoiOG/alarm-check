import 'dart:math';

import 'package:flutter/material.dart';

import 'puzzle_logic.dart';

Widget buildPuzzle(String type,
    {required VoidCallback onSolved,
    required VoidCallback onMistake,
    Key? key}) {
  switch (type) {
    case 'simon':
      return SimonPuzzle(key: key, onSolved: onSolved, onMistake: onMistake);
    case 'memory':
      return MemoryPuzzle(key: key, onSolved: onSolved, onMistake: onMistake);
    case 'odd':
      return OddOnePuzzle(key: key, onSolved: onSolved, onMistake: onMistake);
    default:
      return BinaryPuzzle(key: key, onSolved: onSolved, onMistake: onMistake);
  }
}

// ---------------- Simon Says ----------------

class SimonPuzzle extends StatefulWidget {
  final VoidCallback onSolved;
  final VoidCallback onMistake;
  final int length;
  const SimonPuzzle(
      {super.key,
      required this.onSolved,
      required this.onMistake,
      this.length = 4});

  @override
  State<SimonPuzzle> createState() => _SimonPuzzleState();
}

class _SimonPuzzleState extends State<SimonPuzzle> {
  final colors = [Colors.red, Colors.green, Colors.blue, Colors.yellow];
  late List<int> seq;
  List<int> taps = [];
  int lit = -1;
  bool showing = true;
  String msg = 'Watch the pattern...';

  @override
  void initState() {
    super.initState();
    seq = makeSequence(Random(), widget.length);
    play();
  }

  Future<void> play() async {
    setState(() {
      showing = true;
      taps = [];
      msg = 'Watch the pattern...';
    });
    await Future.delayed(const Duration(milliseconds: 700));
    for (final c in seq) {
      if (!mounted) return;
      setState(() => lit = c);
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      setState(() => lit = -1);
      await Future.delayed(const Duration(milliseconds: 250));
    }
    if (!mounted) return;
    setState(() {
      showing = false;
      msg = 'Your turn! Tap them in the same order';
    });
  }

  void tap(int i) {
    if (showing) return;
    taps.add(i);
    if (!simonOk(seq, taps)) {
      widget.onMistake();
      setState(() => msg = 'Wrong! Watch again');
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) play();
      });
    } else if (simonDone(seq, taps)) {
      widget.onSolved();
    } else {
      setState(() => msg = '${taps.length} / ${seq.length}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(msg, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 16),
        SizedBox(
          width: 280,
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              for (var i = 0; i < 4; i++)
                GestureDetector(
                  onTap: () => tap(i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: lit == i ? colors[i].shade200 : colors[i].shade700,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------- Binary Decoder ----------------

class BinaryPuzzle extends StatefulWidget {
  final VoidCallback onSolved;
  final VoidCallback onMistake;
  final int bits;
  const BinaryPuzzle(
      {super.key,
      required this.onSolved,
      required this.onMistake,
      this.bits = 5});

  @override
  State<BinaryPuzzle> createState() => _BinaryPuzzleState();
}

class _BinaryPuzzleState extends State<BinaryPuzzle> {
  late String binary;
  final ctrl = TextEditingController();
  String msg = 'Convert this binary number to decimal';

  @override
  void initState() {
    super.initState();
    binary = randomBinary(Random(), widget.bits);
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void check() {
    if (checkBinary(binary, ctrl.text)) {
      widget.onSolved();
    } else {
      widget.onMistake();
      ctrl.clear();
      setState(() => msg = 'Nope, try again');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(msg, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 16),
        Text(binary,
            key: const Key('binaryText'),
            style: const TextStyle(
                fontSize: 44, fontFamily: 'monospace', letterSpacing: 6)),
        const SizedBox(height: 16),
        SizedBox(
          width: 200,
          child: TextField(
            key: const Key('binaryInput'),
            controller: ctrl,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
                border: OutlineInputBorder(), hintText: 'Answer'),
            onSubmitted: (_) => check(),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: check, child: const Text('Check')),
      ],
    );
  }
}

// ---------------- Memory Match ----------------

class MemoryPuzzle extends StatefulWidget {
  final VoidCallback onSolved;
  final VoidCallback onMistake;
  final int pairs;
  const MemoryPuzzle(
      {super.key,
      required this.onSolved,
      required this.onMistake,
      this.pairs = 6});

  @override
  State<MemoryPuzzle> createState() => _MemoryPuzzleState();
}

class _MemoryPuzzleState extends State<MemoryPuzzle> {
  static const symbols = ['🍎', '🐶', '⭐', '🚗', '🎈', '🌙', '🍕', '⚽'];
  late List<int> deck;
  Set<int> matched = {};
  int? first;
  int? second;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    deck = makeDeck(Random(), widget.pairs);
  }

  // wrong flips don't count as mistakes, that's just how the game works
  void flip(int i) {
    if (busy || matched.contains(i) || i == first) return;
    if (first == null) {
      setState(() => first = i);
      return;
    }
    setState(() => second = i);
    if (isMatch(deck, first!, i)) {
      setState(() {
        matched.addAll([first!, i]);
        first = null;
        second = null;
      });
      if (matched.length == deck.length) widget.onSolved();
    } else {
      busy = true;
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        setState(() {
          first = null;
          second = null;
          busy = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('Find all the matching pairs',
            style: TextStyle(fontSize: 18)),
        const SizedBox(height: 16),
        SizedBox(
          width: 320,
          child: GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (var i = 0; i < deck.length; i++)
                GestureDetector(
                  onTap: () => flip(i),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: matched.contains(i)
                          ? Colors.green.shade200
                          : Colors.indigo.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      matched.contains(i) || i == first || i == second
                          ? symbols[deck[i]]
                          : '?',
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------- Odd One Out ----------------

class OddOnePuzzle extends StatefulWidget {
  final VoidCallback onSolved;
  final VoidCallback onMistake;
  final int rounds;
  const OddOnePuzzle(
      {super.key,
      required this.onSolved,
      required this.onMistake,
      this.rounds = 3});

  @override
  State<OddOnePuzzle> createState() => _OddOnePuzzleState();
}

class _OddOnePuzzleState extends State<OddOnePuzzle> {
  final r = Random();
  late OddRound round;
  int roundNum = 1;
  String msg = '';

  @override
  void initState() {
    super.initState();
    round = makeOddRound(r, 16);
  }

  void pick(int i) {
    if (checkOdd(round, i)) {
      if (roundNum == widget.rounds) {
        widget.onSolved();
        return;
      }
      setState(() {
        roundNum++;
        round = makeOddRound(r, 16);
        msg = 'Nice!';
      });
    } else {
      widget.onMistake();
      setState(() => msg = 'Not that one');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Tap the one that is different ($roundNum/${widget.rounds})',
            style: const TextStyle(fontSize: 18)),
        Text(msg),
        const SizedBox(height: 12),
        SizedBox(
          width: 300,
          child: GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (var i = 0; i < round.items.length; i++)
                OutlinedButton(
                  onPressed: () => pick(i),
                  child: Text(round.items[i],
                      style: const TextStyle(fontSize: 26)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
