using System.Text.Json.Serialization;

namespace AlarmCheck.Core;

public class SavedData
{
    public List<Alarm> Alarms { get; set; } = new();
    public Tracker Tracker { get; set; } = new();
}

// Explicit metadata keeps JSON storage compatible with trimmed WebAssembly builds.
[JsonSerializable(typeof(SavedData))]
public partial class StorageJsonContext : JsonSerializerContext { }
