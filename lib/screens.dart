import 'package:flutter/material.dart';

import 'achievements.dart';
import 'models.dart';
import 'puzzles.dart';
import 'storage.dart';

// ---------------- Create / edit alarm ----------------

class AlarmEditScreen extends StatefulWidget {
  final Alarm? alarm;
  const AlarmEditScreen({super.key, this.alarm});

  @override
  State<AlarmEditScreen> createState() => _AlarmEditScreenState();
}

class _AlarmEditScreenState extends State<AlarmEditScreen> {
  late TimeOfDay time;
  late TextEditingController label;
  late Set<String> picked;

  @override
  void initState() {
    super.initState();
    final a = widget.alarm;
    time = a == null
        ? TimeOfDay.now()
        : TimeOfDay(hour: a.hour, minute: a.minute);
    label = TextEditingController(text: a?.label ?? '');
    picked = a == null ? {'binary'} : a.puzzles.toSet();
  }

  @override
  void dispose() {
    label.dispose();
    super.dispose();
  }

  void save() {
    if (picked.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pick at least one puzzle')));
      return;
    }
    final alarm = Alarm(
      id: widget.alarm?.id ?? DateTime.now().millisecondsSinceEpoch,
      hour: time.hour,
      minute: time.minute,
      label: label.text.trim(),
      // keep the order the same as allPuzzles
      puzzles: allPuzzles.where(picked.contains).toList(),
      enabled: widget.alarm?.enabled ?? true,
    );
    Navigator.pop(context, alarm);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.alarm == null ? 'New Alarm' : 'Edit Alarm')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: TextButton(
              onPressed: () async {
                final t =
                    await showTimePicker(context: context, initialTime: time);
                if (t != null) setState(() => time = t);
              },
              child: Text(time.format(context),
                  style: const TextStyle(fontSize: 48)),
            ),
          ),
          TextField(
            controller: label,
            decoration: const InputDecoration(
                labelText: 'Label (optional)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          const Text('Puzzles to turn it off',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          for (final p in allPuzzles)
            CheckboxListTile(
              title: Text(puzzleNames[p]!),
              value: picked.contains(p),
              onChanged: (v) => setState(() {
                if (v == true) {
                  picked.add(p);
                } else {
                  picked.remove(p);
                }
              }),
            ),
          const SizedBox(height: 16),
          FilledButton(onPressed: save, child: const Text('Save')),
        ],
      ),
    );
  }
}

// ---------------- Alarm going off ----------------

class RingScreen extends StatefulWidget {
  final Alarm alarm;
  final Tracker tracker;
  const RingScreen({super.key, required this.alarm, required this.tracker});

  @override
  State<RingScreen> createState() => _RingScreenState();
}

class _RingScreenState extends State<RingScreen> {
  int index = 0;
  int mistakes = 0;
  final start = DateTime.now();
  final newOnes = <String>[];

  void gotAchievements(List<String> ids) {
    newOnes.addAll(ids);
    for (final id in ids) {
      final a = findAchievement(id);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${a.icon} Achievement: ${a.name}')));
    }
    saveTracker(widget.tracker);
  }

  void onMistake() {
    mistakes++;
    gotAchievements(widget.tracker.mistakeMade(DateTime.now()));
  }

  void onSolved() {
    final now = DateTime.now();
    gotAchievements(
        widget.tracker.puzzleSolved(widget.alarm.puzzles[index], now));
    if (index < widget.alarm.puzzles.length - 1) {
      setState(() => index++);
      return;
    }
    final took = now.difference(start);
    gotAchievements(widget.tracker.alarmFinished(
        mistakesThisAlarm: mistakes, took: took, now: now));
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DoneScreen(took: took, mistakes: mistakes, newOnes: newOnes),
      ),
    );
  }

  Future<void> emergency() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Emergency dismiss?'),
        content: const Text("This turns the alarm off but won't count it."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Dismiss')),
        ],
      ),
    );
    if (ok == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final puzzles = widget.alarm.puzzles;
    return PopScope(
      canPop: false, // can't just back out of the alarm
      child: Scaffold(
        backgroundColor: Colors.orange.shade50,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('⏰ WAKE UP!',
                    style:
                        TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
                Text(
                    '${widget.alarm.timeText()}  ${widget.alarm.label}'.trim(),
                    style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 8),
                Text(
                    'Puzzle ${index + 1} of ${puzzles.length}: ${puzzleNames[puzzles[index]]}',
                    style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 24),
                buildPuzzle(puzzles[index],
                    key: ValueKey(index),
                    onSolved: onSolved,
                    onMistake: onMistake),
                const SizedBox(height: 32),
                TextButton(
                    onPressed: emergency,
                    child: const Text('Emergency dismiss')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Alarm finished ----------------

class DoneScreen extends StatelessWidget {
  final Duration took;
  final int mistakes;
  final List<String> newOnes;
  const DoneScreen(
      {super.key,
      required this.took,
      required this.mistakes,
      required this.newOnes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("☀️ You're up!",
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('Took ${took.inMinutes}m ${took.inSeconds % 60}s'),
              Text('Mistakes: $mistakes'),
              const SizedBox(height: 16),
              if (newOnes.isNotEmpty) ...[
                const Text('New achievements:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                for (final id in newOnes)
                  Text(
                      '${findAchievement(id).icon} ${findAchievement(id).name}'),
              ],
              const SizedBox(height: 24),
              FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done')),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- Achievements ----------------

class AchievementsScreen extends StatelessWidget {
  final Tracker tracker;
  const AchievementsScreen({super.key, required this.tracker});

  @override
  Widget build(BuildContext context) {
    final t = tracker;
    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${t.unlocked.length}/${achievementList.length} unlocked\n'
              'Puzzles solved: ${t.puzzlesDone}   Alarms done: ${t.alarmsDone}\n'
              'Mistakes: ${t.mistakes}   Streak: ${t.streak} days',
              style: const TextStyle(fontSize: 16),
            ),
          ),
          for (final a in achievementList)
            ListTile(
              leading: Opacity(
                opacity: t.unlocked.containsKey(a.id) ? 1 : 0.3,
                child: Text(a.icon, style: const TextStyle(fontSize: 30)),
              ),
              title: Text(a.name),
              subtitle: Text(a.desc),
              trailing: t.unlocked.containsKey(a.id)
                  ? Text(t.unlocked[a.id]!)
                  : const Icon(Icons.lock_outline),
            ),
        ],
      ),
    );
  }
}
