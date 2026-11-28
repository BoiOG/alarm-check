import 'package:alarm_check/main.dart';
import 'package:alarm_check/puzzles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('home screen starts empty and opens achievements',
      (tester) async {
    await tester.pumpWidget(const AlarmCheckApp());
    await tester.pumpAndSettle();
    expect(find.text('No alarms yet. Tap + to add one.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.emoji_events));
    await tester.pumpAndSettle();
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('Early Bird'), findsOneWidget);
  });

  testWidgets('add alarm shows up on home screen', (tester) async {
    await tester.pumpWidget(const AlarmCheckApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('New Alarm'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'gym');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('gym'), findsOneWidget);
    expect(find.textContaining('Binary Decoder'), findsOneWidget);
  });

  testWidgets('binary puzzle: wrong then right', (tester) async {
    var solved = 0;
    var wrong = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BinaryPuzzle(
            onSolved: () => solved++, onMistake: () => wrong++),
      ),
    ));

    final binary = tester.widget<Text>(find.byKey(const Key('binaryText'))).data!;
    final answer = int.parse(binary, radix: 2);

    await tester.enterText(find.byKey(const Key('binaryInput')), '${answer + 1}');
    await tester.tap(find.text('Check'));
    await tester.pump();
    expect(wrong, 1);
    expect(solved, 0);

    await tester.enterText(find.byKey(const Key('binaryInput')), '$answer');
    await tester.tap(find.text('Check'));
    await tester.pump();
    expect(solved, 1);
  });
}
