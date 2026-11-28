import 'models.dart';

class Achievement {
  final String id;
  final String name;
  final String desc;
  final String icon;
  const Achievement(this.id, this.name, this.desc, this.icon);
}

const achievementList = [
  Achievement('early_bird', 'Early Bird',
      'Finish an alarm within 5 minutes of it going off', '🐦'),
  Achievement('first_mistake', 'First Mistake',
      'Get a puzzle wrong for the first time', '🙈'),
  Achievement('perfect_run', 'Perfect Run',
      'Finish an alarm without any mistakes', '💯'),
  Achievement('brain_power', 'Brain Power', 'Solve a Binary Decoder', '🧠'),
  Achievement('memory_master', 'Memory Master', 'Finish a Memory Match', '🃏'),
  Achievement('sharp_eyes', 'Sharp Eyes', 'Solve an Odd One Out', '👀'),
  Achievement('simon_champion', 'Simon Champion', 'Beat Simon Says', '🎵'),
  Achievement('consistency', 'Consistency',
      'Finish alarms 3 days in a row', '📅'),
  Achievement('puzzle_veteran', 'Puzzle Veteran', 'Solve 25 puzzles', '🏅'),
  Achievement('wake_up_warrior', 'Wake-Up Warrior', 'Finish 10 alarms', '⚔️'),
];

Achievement findAchievement(String id) =>
    achievementList.firstWhere((a) => a.id == id);

const puzzleAchievement = {
  'binary': 'brain_power',
  'memory': 'memory_master',
  'odd': 'sharp_eyes',
  'simon': 'simon_champion',
};

// keeps track of stats and which achievements are unlocked
// each method returns the ids of anything that just got unlocked
class Tracker {
  int puzzlesDone;
  int alarmsDone;
  int mistakes;
  int streak;
  String? lastDay;
  Map<String, String> unlocked; // id -> date earned

  Tracker({
    this.puzzlesDone = 0,
    this.alarmsDone = 0,
    this.mistakes = 0,
    this.streak = 0,
    this.lastDay,
    Map<String, String>? unlocked,
  }) : unlocked = unlocked ?? {};

  List<String> _unlock(String id, DateTime now) {
    if (unlocked.containsKey(id)) return [];
    unlocked[id] = dateStr(now);
    return [id];
  }

  List<String> puzzleSolved(String type, DateTime now) {
    puzzlesDone++;
    final got = <String>[];
    final id = puzzleAchievement[type];
    if (id != null) got.addAll(_unlock(id, now));
    if (puzzlesDone >= 25) got.addAll(_unlock('puzzle_veteran', now));
    return got;
  }

  List<String> mistakeMade(DateTime now) {
    mistakes++;
    return _unlock('first_mistake', now);
  }

  List<String> alarmFinished(
      {required int mistakesThisAlarm,
      required Duration took,
      required DateTime now}) {
    alarmsDone++;

    final today = dateStr(now);
    final yesterday = dateStr(now.subtract(const Duration(days: 1)));
    if (lastDay == yesterday) {
      streak++;
    } else if (lastDay != today) {
      streak = 1;
    }
    lastDay = today;

    final got = <String>[];
    if (took.inMinutes < 5) got.addAll(_unlock('early_bird', now));
    if (mistakesThisAlarm == 0) got.addAll(_unlock('perfect_run', now));
    if (streak >= 3) got.addAll(_unlock('consistency', now));
    if (alarmsDone >= 10) got.addAll(_unlock('wake_up_warrior', now));
    return got;
  }

  Map<String, dynamic> toJson() => {
        'puzzlesDone': puzzlesDone,
        'alarmsDone': alarmsDone,
        'mistakes': mistakes,
        'streak': streak,
        'lastDay': lastDay,
        'unlocked': unlocked,
      };

  factory Tracker.fromJson(Map<String, dynamic> j) => Tracker(
        puzzlesDone: j['puzzlesDone'] ?? 0,
        alarmsDone: j['alarmsDone'] ?? 0,
        mistakes: j['mistakes'] ?? 0,
        streak: j['streak'] ?? 0,
        lastDay: j['lastDay'],
        unlocked: Map<String, String>.from(j['unlocked'] ?? {}),
      );
}
