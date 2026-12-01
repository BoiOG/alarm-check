namespace AlarmCheck.Core;

public record Achievement(string Id, string Name, string Description, string Icon);

public static class Achievements
{
    public static readonly Achievement[] All =
    {
        new("early_bird", "Early Bird", "Finish an alarm within 5 minutes of it going off", "🐦"),
        new("first_mistake", "First Mistake", "Get a puzzle wrong for the first time", "🙈"),
        new("perfect_run", "Perfect Run", "Finish an alarm without any mistakes", "💯"),
        new("brain_power", "Brain Power", "Solve a Binary Decoder", "🧠"),
        new("memory_master", "Memory Master", "Finish a Memory Match", "🃏"),
        new("sharp_eyes", "Sharp Eyes", "Solve an Odd One Out", "👀"),
        new("simon_champion", "Simon Champion", "Beat Simon Says", "🎵"),
        new("consistency", "Consistency", "Finish alarms 3 days in a row", "📅"),
        new("puzzle_veteran", "Puzzle Veteran", "Solve 25 puzzles", "🏅"),
        new("wake_up_warrior", "Wake-Up Warrior", "Finish 10 alarms", "⚔️")
    };

    public static Achievement Find(string id) => All.First(a => a.Id == id);
}

public class Tracker
{
    public int PuzzlesDone { get; set; }
    public int AlarmsDone { get; set; }
    public int Mistakes { get; set; }
    public int Streak { get; set; }
    public string? LastDay { get; set; }
    public Dictionary<string, string> Unlocked { get; set; } = new();

    private List<string> Unlock(string id, DateTime now)
    {
        if (Unlocked.ContainsKey(id)) return new();
        Unlocked[id] = Alarm.DateString(now);
        return new() { id };
    }

    public List<string> PuzzleSolved(string type, DateTime now)
    {
        PuzzlesDone++;
        string? id = type switch
        {
            "binary" => "brain_power", "memory" => "memory_master",
            "odd" => "sharp_eyes", "simon" => "simon_champion", _ => null
        };
        var got = new List<string>();
        if (id != null) got.AddRange(Unlock(id, now));
        if (PuzzlesDone >= 25) got.AddRange(Unlock("puzzle_veteran", now));
        return got;
    }

    public List<string> MistakeMade(DateTime now)
    {
        Mistakes++;
        return Unlock("first_mistake", now);
    }

    public List<string> AlarmFinished(int mistakesThisAlarm, TimeSpan took, DateTime now)
    {
        AlarmsDone++;
        string today = Alarm.DateString(now);
        if (LastDay == Alarm.DateString(now.AddDays(-1))) Streak++;
        else if (LastDay != today) Streak = 1;
        LastDay = today;
        var got = new List<string>();
        if (took < TimeSpan.FromMinutes(5)) got.AddRange(Unlock("early_bird", now));
        if (mistakesThisAlarm == 0) got.AddRange(Unlock("perfect_run", now));
        if (Streak >= 3) got.AddRange(Unlock("consistency", now));
        if (AlarmsDone >= 10) got.AddRange(Unlock("wake_up_warrior", now));
        return got;
    }
}
