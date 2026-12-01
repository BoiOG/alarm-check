using System.Globalization;

namespace AlarmCheck.Core;

public class Alarm
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public int Hour { get; set; }
    public int Minute { get; set; }
    public string Label { get; set; } = "";
    public bool Enabled { get; set; } = true;
    public List<string> Puzzles { get; set; } = new() { "binary" };
    public string? LastRang { get; set; }

    public string TimeText() => new DateTime(2000, 1, 1, Hour, Minute, 0)
        .ToString("h:mm tt", CultureInfo.InvariantCulture);

    public bool ShouldRing(DateTime now) => Enabled && Hour == now.Hour &&
        Minute == now.Minute && LastRang != DateString(now);

    public static string DateString(DateTime now) => now.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
}

public static class PuzzleCatalog
{
    public static readonly string[] All = { "simon", "binary", "memory", "odd" };
    public static readonly Dictionary<string, string> Names = new()
    {
        ["simon"] = "Simon Says", ["binary"] = "Binary Decoder",
        ["memory"] = "Memory Match", ["odd"] = "Odd One Out"
    };
}
