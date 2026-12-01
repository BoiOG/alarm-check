# Alarm Check — JavaScript

A standalone browser port of the Flutter app. The Flutter files are unchanged.

## Run

With Node.js 22 or newer:

```sh
cd javascript
npm start
```

Open **http://localhost:3000**. No install or build is needed to run the app. Any static web server can also serve this folder; opening `index.html` directly with `file://` will not load JavaScript modules reliably.

On Nix, if Node is not installed, use `nix shell nixpkgs#nodejs_22` first.

## Test

```sh
npm ci
npm test
```

Tests use Node's test runner and jsdom for interface interactions. They cover the original puzzle logic, achievement/model behavior, and home/add/binary flows, plus editing, deletion, scheduling, persistence, emergency dismissal, puzzle validation, and other puzzles.

## Features and limits

- Add, edit, delete (button or swipe left), enable/disable, and immediately test alarms.
- Select Simon Says, Binary Decoder, Memory Match, and Odd One Out in the original order.
- Complete every selected puzzle to finish an alarm; emergency dismissal does not count as completion.
- All 10 achievements, puzzle/alarm/mistake stats, and daily streaks.
- Alarms and stats persist in this browser's localStorage. They are separate from the Flutter app's storage; no automatic migration.
- Like the Flutter version, checks run every five seconds and each alarm rings at most once per day. Keep the page open and the device awake. Background tabs may be throttled; closed browsers cannot run alarms.
- The original has a visual wake-up screen, not alarm audio; this port preserves that behavior.
- Memory mismatches do not count as mistakes, just as in the original.

## Files

- `src/models.js`, `src/puzzle-logic.js`, `src/achievements.js`: pure application rules.
- `src/storage.js`: browser persistence.
- `src/puzzles.js`: interactive puzzle screens and timer cleanup.
- `src/app.js`: alarm management, navigation, scheduling, and completion flow.
- `index.html`, `styles.css`: responsive, keyboard-accessible interface with the original orange theme.
- `server.js`: dependency-free local static server.
