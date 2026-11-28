import 'package:alarm_check/achievements.dart';
import 'package:alarm_check/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day1 = DateTime(2026, 11, 20, 7, 0);

  test('solving a puzzle unlocks its achievement once', () {
    final t = Tracker();
    expect(t.puzzleSolved('binary', day1), ['brain_power']);
    expect(t.puzzleSolved('binary', day1), []);
    expect(t.puzzlesDone, 2);
    expect(t.unlocked['brain_power'], '2026-11-20');
  });

  test('first mistake', () {
    final t = Tracker();
    expect(t.mistakeMade(day1), ['first_mistake']);
    expect(t.mistakeMade(day1), []);
    expect(t.mistakes, 2);
  });

  test('fast alarm with no mistakes', () {
    final t = Tracker();
    final got = t.alarmFinished(
        mistakesThisAlarm: 0, took: const Duration(minutes: 2), now: day1);
    expect(got, containsAll(['early_bird', 'perfect_run']));
  });

  test('slow alarm with mistakes gets nothing', () {
    final t = Tracker();
    final got = t.alarmFinished(
        mistakesThisAlarm: 2, took: const Duration(minutes: 10), now: day1);
    expect(got, isEmpty);
    expect(t.alarmsDone, 1);
  });

  test('streak and consistency', () {
    final t = Tracker();
    void finish(DateTime d) => t.alarmFinished(
        mistakesThisAlarm: 1, took: const Duration(minutes: 10), now: d);

    finish(day1);
    finish(day1.add(const Duration(days: 1)));
    expect(t.streak, 2);
    expect(t.unlocked.containsKey('consistency'), false);
    finish(day1.add(const Duration(days: 2)));
    expect(t.streak, 3);
    expect(t.unlocked.containsKey('consistency'), true);

    // skipping a day resets it
    finish(day1.add(const Duration(days: 5)));
    expect(t.streak, 1);
  });

  test('two alarms on the same day dont double the streak', () {
    final t = Tracker();
    t.alarmFinished(
        mistakesThisAlarm: 0, took: Duration.zero, now: day1);
    t.alarmFinished(
        mistakesThisAlarm: 0, took: Duration.zero, now: day1);
    expect(t.streak, 1);
  });

  test('veteran and warrior counts', () {
    final t = Tracker();
    for (var i = 0; i < 24; i++) {
      t.puzzleSolved('odd', day1);
    }
    expect(t.unlocked.containsKey('puzzle_veteran'), false);
    expect(t.puzzleSolved('odd', day1), ['puzzle_veteran']);

    for (var i = 0; i < 10; i++) {
      t.alarmFinished(mistakesThisAlarm: 1, took: Duration.zero, now: day1);
    }
    expect(t.unlocked.containsKey('wake_up_warrior'), true);
  });

  test('tracker saves and loads', () {
    final t = Tracker();
    t.puzzleSolved('simon', day1);
    t.mistakeMade(day1);
    final copy = Tracker.fromJson(t.toJson());
    expect(copy.puzzlesDone, 1);
    expect(copy.mistakes, 1);
    expect(copy.unlocked, t.unlocked);
  });

  group('alarm', () {
    test('time text', () {
      expect(Alarm(id: 1, hour: 0, minute: 5).timeText(), '12:05 AM');
      expect(Alarm(id: 1, hour: 13, minute: 30).timeText(), '1:30 PM');
    });

    test('rings once at the right minute', () {
      final a = Alarm(id: 1, hour: 7, minute: 0);
      expect(a.shouldRing(day1), true);
      expect(a.shouldRing(DateTime(2026, 11, 20, 7, 1)), false);
      a.lastRang = dateStr(day1);
      expect(a.shouldRing(day1), false);
      a.enabled = false;
      expect(a.shouldRing(day1.add(const Duration(days: 1))), false);
    });

    test('saves and loads', () {
      final a = Alarm(id: 5, hour: 6, minute: 45, label: 'class',
          puzzles: ['simon', 'odd']);
      final b = Alarm.fromJson(a.toJson());
      expect(b.timeText(), '6:45 AM');
      expect(b.label, 'class');
      expect(b.puzzles, ['simon', 'odd']);
    });
  });
}
