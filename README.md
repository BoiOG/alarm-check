# Alarm Check

CS 354 final project (Ahmed's version). An alarm clock where you have to solve puzzles to turn it off, made with Dart + Flutter.

**Try it:** https://boiog.github.io/alarm-check/

## Features
- Create, edit, delete (swipe left) and turn alarms on/off
- Pick which puzzles each alarm uses
- 4 puzzles: Simon Says, Binary Decoder, Memory Match, Odd One Out
- Emergency dismiss button (doesn't count as finishing the alarm)
- 10 achievements + stats (puzzles solved, alarms done, mistakes, streak)
- Everything is saved locally with `shared_preferences`
- ▶ button on each alarm to test it right away

Note: alarms only go off while the app is open. Running in the background on Android would need a plugin like `android_alarm_manager_plus`.

## Running it
```
flutter pub get
flutter run -d chrome
```
To run on Android: `flutter run` with a phone or emulator connected.

## Tests
```
flutter test
```
- `test/puzzle_logic_test.dart` - checking answers for each puzzle
- `test/achievements_test.dart` - achievement unlocks, streaks, saving/loading
- `test/widget_test.dart` - home screen, adding an alarm, binary puzzle

GitHub Actions runs the tests on every push and puts the web version on GitHub Pages.

## Code layout
- `lib/main.dart` - app + home screen, checks alarms every 5 seconds
- `lib/models.dart` - Alarm class
- `lib/achievements.dart` - achievement list and the Tracker (stats + unlock rules)
- `lib/puzzle_logic.dart` - puzzle rules (no UI, so they're easy to test)
- `lib/puzzles.dart` - puzzle widgets
- `lib/screens.dart` - edit alarm, ringing, done, and achievements screens
- `lib/storage.dart` - saving/loading
