# Alarm Check — C# / Blazor WebAssembly

CS354 alternate-language implementation of the supplied Ahmed Dart/Flutter Alarm Check project. C# controls the alarms, puzzles, progress, and UI events. Razor markup and CSS implement the browser interface. Blazor WebAssembly runs the C# in the browser; no backend or database is needed.

## Run locally

1. Install the [.NET 10 SDK](https://dotnet.microsoft.com/en-us/download/dotnet/10.0) (SDK, not just runtime).
2. Extract this ZIP, open a terminal in the `AlarmCheck-CSharp` folder and run:

```sh
dotnet restore AlarmCheck/AlarmCheck.csproj
dotnet run --project AlarmCheck --urls http://localhost:5100
```

3. Open http://localhost:5100 in a browser. Keep that tab open. Stop the terminal server with Ctrl+C.

If port 5100 is in use, change it in the command and browser address. The first restore requires internet access to NuGet. The project uses the latest stable 10.0.x patch of the Blazor packages on restore.

## Features

- Create, edit, delete, enable and disable daily alarms, sorted by time.
- Select one or more puzzles per alarm. Press ▶ to test immediately.
- Simon Says: repeat a four-color sequence; wrong input replays the sequence.
- Binary Decoder: convert a five-bit number to decimal.
- Memory Match: find six matching pairs; mismatched cards flip back and do not count as mistakes, matching the Dart implementation.
- Odd One Out: find the different item in three rounds of 16 symbols.
- Normal dismissal requires finishing all selected puzzles. Emergency dismissal requires confirmation and does not count as a completed alarm.
- All ten original achievements, including Early Bird (under 5 minutes), Perfect Run (zero mistakes), 3-day streak, 25 solved puzzles, and 10 completed alarms.
- Alarm settings and tracker data persist in browser localStorage on the same origin/browser profile.

## Tests

```sh
dotnet run --project AlarmCheck.Tests
```

This is a dependency-free console test harness with 22 named automated checks; it returns a nonzero exit code on failure. It ports the 19 original non-UI test cases and adds three checks. The original three Flutter widget tests are replaced by the manual browser checks below, rather than a browser automation dependency. The GitHub Actions workflow builds the app, runs these checks and publishes on push/PR. The supplied code has not been compiled or executed in the creation environment (no .NET SDK and no package network access). Run the commands above before reporting results.

Manual browser checks:

1. Open a fresh page: empty alarm list; achievements screen shows 10 locked awards.
2. Add a label, time and all four puzzles. Save, edit, toggle, and delete a separate test alarm. Verify that saving with no puzzles selected is blocked.
3. Press ▶. Repeat the Simon sequence, solve the binary number, match all six pairs, and select the odd symbol in three rounds. Try a wrong binary answer first; verify First Mistake and no Perfect Run for that alarm.
4. Check the completion screen and the achievement totals. Reload and verify saved settings/stats.
5. Test emergency dismissal and confirm that the number of completed alarms does not increase.
6. Set an enabled alarm one minute into the future; wait with the tab open and verify it opens automatically. Return home within the same minute; confirm it does not ring again.

## Publish as a website

```sh
dotnet publish AlarmCheck/AlarmCheck.csproj -c Release -o publish
```

Serve/upload the contents of `publish/wwwroot` to a static hosting service (for example GitHub Pages). Do not double-click index.html; use HTTP(S). The relative base href supports deployment at a directory URL ending in `/`. For GitHub Pages, include an empty `.nojekyll` file at the published site root so `_framework` is served. GitHub Actions here verifies builds but does not deploy the site automatically.

## File layout

- `AlarmCheck/Core/Alarm.cs` — alarm model and puzzle names
- `AlarmCheck/Core/PuzzleLogic.cs` — puzzle generation and validation
- `AlarmCheck/Core/Tracker.cs` — achievement catalog, counters and unlock rules
- `AlarmCheck/Core/SavedData.cs` — persisted data model
- `AlarmCheck/App.razor` — home, edit, ringing, completion, achievements, scheduling and persistence
- `AlarmCheck/Components/PuzzlePanel.razor` — interactive puzzle screens
- `AlarmCheck/wwwroot/` — browser startup HTML and CSS
- `AlarmCheck.Tests/Program.cs` — 22 automated core logic checks

## Comparison and limitations

The C# version uses the same feature set and puzzle parameters as the supplied Dart project, not the larger planned proposal. Both use a five-second foreground scheduling loop and neither has alarm audio or reliable background/closed-tab alarms. Browser throttling/sleep may cause a scheduled minute to be missed. This is a class prototype, not a dependable real alarm clock. The web UI uses a delete button rather than a mobile swipe gesture and a browser time input rather than Flutter's picker. Browser storage is separate from the original Flutter app. A scheduled alarm can interrupt an unfinished edit, as with the original scheduling approach. No performance measurements or passing test results are claimed until tested on a real machine.

For the presentation, compare the same user workflow in both versions, measure startup and operation times on the same machine, count application source lines consistently (including Razor code/markup and Flutter UI code; report CSS separately), and discuss C# types, LINQ, async/await, Razor event callbacks and WebAssembly compared to Dart widgets and Futures.

References: [Blazor WebAssembly hosting](https://learn.microsoft.com/en-us/aspnet/core/blazor/host-and-deploy/webassembly/?view=aspnetcore-10.0), [Blazor project structure](https://learn.microsoft.com/en-us/aspnet/core/blazor/project-structure?view=aspnetcore-10.0), and the supplied alarm-check-main.zip.
