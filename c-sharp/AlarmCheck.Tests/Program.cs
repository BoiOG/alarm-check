using AlarmCheck.Core;
using System.Text.Json;

int passed = 0, failed = 0;
var day1 = new DateTime(2026, 11, 20, 7, 0, 0);
void Test(string name, Action check)
{
    try { check(); passed++; Console.WriteLine($"PASS {name}"); }
    catch (Exception e) { failed++; Console.WriteLine($"FAIL {name}: {e.Message}"); }
}
void Assert(bool condition)
{
    if (!condition) throw new Exception("Assertion failed");
}

Test("Binary: checks answers", () =>
{
    Assert(PuzzleLogic.CheckBinary("1010", "10"));
    Assert(PuzzleLogic.CheckBinary("1010", " 10 "));
    Assert(!PuzzleLogic.CheckBinary("1010", "9"));
    Assert(!PuzzleLogic.CheckBinary("1010", "abc"));
    Assert(PuzzleLogic.CheckBinary("11111", "31"));
});
Test("Binary: random numbers have five bits and start with 1", () =>
{
    var r = new Random(1);
    for (int i = 0; i < 20; i++)
    {
        string b = PuzzleLogic.RandomBinary(r, 5);
        Assert(b.Length == 5 && b[0] == '1' && b.All(c => c == '0' || c == '1'));
    }
});
int[] seq = { 0, 2, 1, 3 };
Test("Simon: partial taps", () =>
{
    Assert(PuzzleLogic.SimonOk(seq, Array.Empty<int>()));
    Assert(PuzzleLogic.SimonOk(seq, new[] { 0, 2 }));
    Assert(!PuzzleLogic.SimonDone(seq, new[] { 0, 2 }));
});
Test("Simon: wrong tap", () => Assert(!PuzzleLogic.SimonOk(seq, new[] { 0, 1 })));
Test("Simon: complete sequence", () =>
{
    Assert(PuzzleLogic.SimonDone(seq, new[] { 0, 2, 1, 3 }));
    Assert(!PuzzleLogic.SimonOk(seq, new[] { 0, 2, 1, 3, 0 }));
});
Test("Memory: each card occurs twice", () =>
{
    var deck = PuzzleLogic.MakeDeck(new Random(2), 6);
    Assert(deck.Count == 12);
    for (int i = 0; i < 6; i++) Assert(deck.Count(c => c == i) == 2);
});
Test("Memory: matching cards", () =>
{
    int[] deck = { 0, 1, 0, 1 };
    Assert(PuzzleLogic.IsMatch(deck, 0, 2));
    Assert(!PuzzleLogic.IsMatch(deck, 0, 1));
    Assert(!PuzzleLogic.IsMatch(deck, 0, 0));
});
Test("Odd: exactly one different item", () =>
{
    var round = PuzzleLogic.MakeOddRound(new Random(3), 16);
    Assert(round.Items.Length == 16);
    Assert(round.Items.Count(x => x == round.Items[round.OddIndex]) == 1);
    Assert(PuzzleLogic.CheckOdd(round, round.OddIndex));
    Assert(!PuzzleLogic.CheckOdd(round, (round.OddIndex + 1) % 16));
});
Test("Achievement: puzzle unlocks once", () =>
{
    var t = new Tracker();
    Assert(t.PuzzleSolved("binary", day1).SequenceEqual(new[] { "brain_power" }));
    Assert(t.PuzzleSolved("binary", day1).Count == 0);
    Assert(t.PuzzlesDone == 2 && t.Unlocked["brain_power"] == "2026-11-20");
});
Test("Achievement: first mistake", () =>
{
    var t = new Tracker();
    Assert(t.MistakeMade(day1).SequenceEqual(new[] { "first_mistake" }));
    Assert(t.MistakeMade(day1).Count == 0 && t.Mistakes == 2);
});
Test("Achievement: fast perfect alarm", () =>
{
    var t = new Tracker();
    var got = t.AlarmFinished(0, TimeSpan.FromMinutes(2), day1);
    Assert(got.Contains("early_bird") && got.Contains("perfect_run"));
});
Test("Achievement: slow alarm with mistakes", () =>
{
    var t = new Tracker();
    Assert(t.AlarmFinished(2, TimeSpan.FromMinutes(10), day1).Count == 0);
    Assert(t.AlarmsDone == 1);
});
Test("Achievement: streak and consistency", () =>
{
    var t = new Tracker();
    void Finish(DateTime d) => t.AlarmFinished(1, TimeSpan.FromMinutes(10), d);
    Finish(day1); Finish(day1.AddDays(1));
    Assert(t.Streak == 2 && !t.Unlocked.ContainsKey("consistency"));
    Finish(day1.AddDays(2));
    Assert(t.Streak == 3 && t.Unlocked.ContainsKey("consistency"));
    Finish(day1.AddDays(5)); Assert(t.Streak == 1);
});
Test("Achievement: same day does not double streak", () =>
{
    var t = new Tracker();
    t.AlarmFinished(0, TimeSpan.Zero, day1);
    t.AlarmFinished(0, TimeSpan.Zero, day1);
    Assert(t.Streak == 1);
});
Test("Achievement: veteran and warrior thresholds", () =>
{
    var t = new Tracker();
    for (int i = 0; i < 24; i++) t.PuzzleSolved("odd", day1);
    Assert(!t.Unlocked.ContainsKey("puzzle_veteran"));
    Assert(t.PuzzleSolved("odd", day1).SequenceEqual(new[] { "puzzle_veteran" }));
    for (int i = 0; i < 10; i++) t.AlarmFinished(1, TimeSpan.Zero, day1);
    Assert(t.Unlocked.ContainsKey("wake_up_warrior"));
});
Test("Tracker: JSON round trip", () =>
{
    var t = new Tracker(); t.PuzzleSolved("simon", day1); t.MistakeMade(day1);
    var copy = JsonSerializer.Deserialize<Tracker>(JsonSerializer.Serialize(t))!;
    Assert(copy.PuzzlesDone == 1 && copy.Mistakes == 1);
    Assert(copy.Unlocked.OrderBy(p => p.Key).SequenceEqual(t.Unlocked.OrderBy(p => p.Key)));
});
Test("Alarm: time text", () =>
{
    Assert(new Alarm { Hour = 0, Minute = 5 }.TimeText() == "12:05 AM");
    Assert(new Alarm { Hour = 13, Minute = 30 }.TimeText() == "1:30 PM");
});
Test("Alarm: rings once per day at the right minute", () =>
{
    var a = new Alarm { Hour = 7, Minute = 0 };
    Assert(a.ShouldRing(day1)); Assert(!a.ShouldRing(day1.AddMinutes(1)));
    a.LastRang = Alarm.DateString(day1); Assert(!a.ShouldRing(day1));
    Assert(a.ShouldRing(day1.AddDays(1)));
    a.Enabled = false; Assert(!a.ShouldRing(day1.AddDays(1)));
});
Test("Alarm: JSON round trip", () =>
{
    var a = new Alarm { Hour = 6, Minute = 45, Label = "class", Puzzles = new() { "simon", "odd" } };
    var b = JsonSerializer.Deserialize<Alarm>(JsonSerializer.Serialize(a))!;
    Assert(b.Id == a.Id && b.TimeText() == "6:45 AM" && b.Label == "class" && b.Puzzles.SequenceEqual(a.Puzzles));
});
Test("All four puzzle achievement mappings", () =>
{
    var t = new Tracker();
    foreach (string p in PuzzleCatalog.All) t.PuzzleSolved(p, day1);
    Assert(t.Unlocked.Count == 4 && t.PuzzlesDone == 4);
});
Test("Early Bird: exact five minutes does not count", () =>
{
    var t = new Tracker();
    t.AlarmFinished(1, TimeSpan.FromMinutes(5), day1);
    Assert(!t.Unlocked.ContainsKey("early_bird"));
});
Test("SavedData: alarms and progress round trip", () =>
{
    var d = new SavedData();
    d.Alarms.Add(new Alarm { Hour = 8, Enabled = false, LastRang = "2026-11-20" });
    d.Tracker.PuzzleSolved("binary", day1);
    var copy = JsonSerializer.Deserialize(JsonSerializer.Serialize(d, StorageJsonContext.Default.SavedData), StorageJsonContext.Default.SavedData)!;
    Assert(copy.Alarms.Count == 1 && !copy.Alarms[0].Enabled && copy.Alarms[0].LastRang == "2026-11-20");
    Assert(copy.Tracker.PuzzlesDone == 1 && copy.Tracker.Unlocked.ContainsKey("brain_power"));
});
Console.WriteLine($"\n{passed} passed, {failed} failed");
return failed == 0 ? 0 : 1;
