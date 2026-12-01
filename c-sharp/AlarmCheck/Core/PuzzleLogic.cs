namespace AlarmCheck.Core;

public record OddRound(string[] Items, int OddIndex);

public static class PuzzleLogic
{
    public static string RandomBinary(Random random, int bits)
    {
        string result = "1";
        for (int i = 1; i < bits; i++)
            result += random.Next(2) == 0 ? "0" : "1";
        return result;
    }

    public static bool CheckBinary(string binary, string answer) =>
        int.TryParse(answer.Trim(), out int value) && value == Convert.ToInt32(binary, 2);

    public static List<int> MakeSequence(Random random, int length)
    {
        var sequence = new List<int>();
        for (int i = 0; i < length; i++) sequence.Add(random.Next(4));
        return sequence;
    }

    public static bool SimonOk(IReadOnlyList<int> sequence, IReadOnlyList<int> taps)
    {
        if (taps.Count > sequence.Count) return false;
        for (int i = 0; i < taps.Count; i++)
            if (taps[i] != sequence[i]) return false;
        return true;
    }

    public static bool SimonDone(IReadOnlyList<int> sequence, IReadOnlyList<int> taps) =>
        sequence.Count == taps.Count && SimonOk(sequence, taps);

    public static List<int> MakeDeck(Random random, int pairs)
    {
        var deck = new List<int>();
        for (int i = 0; i < pairs; i++) { deck.Add(i); deck.Add(i); }
        for (int i = deck.Count - 1; i > 0; i--)
        {
            int j = random.Next(i + 1);
            (deck[i], deck[j]) = (deck[j], deck[i]);
        }
        return deck;
    }

    public static bool IsMatch(IReadOnlyList<int> deck, int a, int b) => a != b && deck[a] == deck[b];

    private static readonly string[][] OddSets =
    {
        new[] { "O", "Q" }, new[] { "b", "d" }, new[] { "E", "F" }, new[] { "8", "B" },
        new[] { "M", "N" }, new[] { "6", "9" }, new[] { "p", "q" }, new[] { "🙂", "🙃" }
    };

    public static OddRound MakeOddRound(Random random, int count)
    {
        var pair = OddSets[random.Next(OddSets.Length)];
        int odd = random.Next(count);
        var items = new string[count];
        for (int i = 0; i < count; i++) items[i] = i == odd ? pair[1] : pair[0];
        return new OddRound(items, odd);
    }

    public static bool CheckOdd(OddRound round, int picked) => picked == round.OddIndex;
}
