const allPuzzles = ['simon', 'binary', 'memory', 'odd'];

const puzzleNames = {
  'simon': 'Simon Says',
  'binary': 'Binary Decoder',
  'memory': 'Memory Match',
  'odd': 'Odd One Out',
};

String two(int n) => n.toString().padLeft(2, '0');

String dateStr(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

class Alarm {
  int id;
  int hour;
  int minute;
  String label;
  bool enabled;
  List<String> puzzles;
  String? lastRang; // so it only goes off once per day

  Alarm({
    required this.id,
    required this.hour,
    required this.minute,
    this.label = '',
    this.enabled = true,
    List<String>? puzzles,
    this.lastRang,
  }) : puzzles = puzzles ?? ['binary'];

  String timeText() {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final ampm = hour < 12 ? 'AM' : 'PM';
    return '$h:${two(minute)} $ampm';
  }

  bool shouldRing(DateTime now) {
    return enabled &&
        now.hour == hour &&
        now.minute == minute &&
        lastRang != dateStr(now);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'label': label,
        'enabled': enabled,
        'puzzles': puzzles,
        'lastRang': lastRang,
      };

  factory Alarm.fromJson(Map<String, dynamic> j) => Alarm(
        id: j['id'],
        hour: j['hour'],
        minute: j['minute'],
        label: j['label'] ?? '',
        enabled: j['enabled'] ?? true,
        puzzles: List<String>.from(j['puzzles'] ?? ['binary']),
        lastRang: j['lastRang'],
      );
}
