import 'dart:async';

import 'package:flutter/material.dart';

import 'achievements.dart';
import 'models.dart';
import 'screens.dart';
import 'storage.dart';

void main() {
  runApp(const AlarmCheckApp());
}

class AlarmCheckApp extends StatelessWidget {
  const AlarmCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alarm Check',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Alarm> alarms = [];
  Tracker tracker = Tracker();
  bool ringing = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    load();
    // check every few seconds if an alarm should go off
    timer = Timer.periodic(const Duration(seconds: 5), (_) => checkAlarms());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> load() async {
    final a = await loadAlarms();
    final t = await loadTracker();
    setState(() {
      alarms = a;
      tracker = t;
    });
  }

  void checkAlarms() {
    if (ringing) return;
    final now = DateTime.now();
    for (final a in alarms) {
      if (a.shouldRing(now)) {
        a.lastRang = dateStr(now);
        saveAlarms(alarms);
        ring(a);
        return;
      }
    }
  }

  Future<void> ring(Alarm a) async {
    ringing = true;
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => RingScreen(alarm: a, tracker: tracker)),
    );
    ringing = false;
    setState(() {}); // stats might have changed
  }

  Future<void> addOrEdit([Alarm? old]) async {
    final result = await Navigator.push<Alarm>(
      context,
      MaterialPageRoute(builder: (_) => AlarmEditScreen(alarm: old)),
    );
    if (result == null) return;
    setState(() {
      if (old == null) {
        alarms.add(result);
      } else {
        alarms[alarms.indexOf(old)] = result;
      }
      alarms.sort((a, b) => (a.hour * 60 + a.minute) - (b.hour * 60 + b.minute));
    });
    saveAlarms(alarms);
  }

  void delete(Alarm a) {
    setState(() => alarms.remove(a));
    saveAlarms(alarms);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alarm Check'),
        actions: [
          IconButton(
            tooltip: 'Achievements',
            icon: const Icon(Icons.emoji_events),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => AchievementsScreen(tracker: tracker)),
            ),
          ),
        ],
      ),
      body: alarms.isEmpty
          ? const Center(child: Text('No alarms yet. Tap + to add one.'))
          : ListView(
              children: [
                for (final a in alarms)
                  Dismissible(
                    key: ValueKey(a.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 16),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) => delete(a),
                    child: ListTile(
                      title: Text(a.timeText(),
                          style: const TextStyle(fontSize: 28)),
                      subtitle: Text([
                        if (a.label.isNotEmpty) a.label,
                        a.puzzles.map((p) => puzzleNames[p]).join(', '),
                      ].join(' • ')),
                      onTap: () => addOrEdit(a),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Test alarm now',
                            icon: const Icon(Icons.play_arrow),
                            onPressed: () => ring(a),
                          ),
                          Switch(
                            value: a.enabled,
                            onChanged: (v) {
                              setState(() => a.enabled = v);
                              saveAlarms(alarms);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => addOrEdit(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
