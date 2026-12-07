# MindRush app (Flutter)

## Setup

Requires the Flutter stable SDK (developed with Flutter 3.50 / Dart 3.14) and a Firebase project. Follow [`docs/firebase-setup.md`](../docs/firebase-setup.md) once; until then the app shows a "Firebase setup needed" screen.

```bash
flutter pub get
flutter run
```

### Using FVM (if you need another Flutter version for other projects)

The repo pins its Flutter version in [`.fvmrc`](../.fvmrc). With [FVM](https://fvm.app) installed (`dart pub global activate fvm`; on Windows also turn on Developer Mode), run once inside the repo:

```bash
fvm install
```

Then use `fvm flutter ...` instead of `flutter ...` in this project, e.g. `fvm flutter pub get` and `fvm flutter run`. Your global Flutter stays untouched.

## Everyday commands

| Command | What it does |
|---|---|
| `flutter analyze` | Static analysis (must report no issues). |
| `flutter test` | Unit and widget tests. |
| `flutter gen-l10n` | Regenerates `lib/core/l10n/generated/` after editing the ARB files. |
| `dart run tool/generate_tokens.dart` | Regenerates color and dimension tokens from `../design/` after a design update. |
| `python3 tool/question_bank_source.py` | Rebuilds `assets/questions/questions_{en,ar}.json` from the sample question source. |

## Structure (BRD section 10)

```
lib/
  app/          bootstrap, routes, bindings (the only place that registers with GetX)
  core/
    clock/      Clock, ServerSyncedClock, FakeClock
    config/     AppSettingsController (language, theme mode)
    errors/     Result<T>, Failure
    events/     EventBus, DomainEvent
    l10n/       ARB files (en, ar) and generated localizations
    theme/      design tokens as ThemeExtensions (generated + hand-written)
    ui/         material.dart: the single Material import (see below)
  features/     one folder per feature; full data/domain/presentation only
                where there are business rules (game, rooms, rewards, leaderboard)
  shared/widgets/  design-system components
```

Open the **Component gallery** (button on every tab) to see every shared
component in every state. The app-bar actions switch Arabic/RTL and light/dark.

## Conventions

- Widgets read tokens via `context.mrColors`, `context.mrText`, `context.mrElevation`. No hard-coded colors or sizes.
- Layout is directional: `EdgeInsetsDirectional`, `AlignmentDirectional`, start/end. Never left/right.
- All user-facing strings come from the ARB files, in both languages.
- Component states are enums whose names match the Figma variants (e.g. `AnswerState.correctReveal`).
- Controllers, use cases and repositories get dependencies through constructors. `Get.put` / `Get.find` only in Bindings (and `GetView` in pages).
- Domain code uses `Clock`, never `DateTime.now()`.

## Solo game (M2)

- `features/game/domain`: `MatchState` (sealed), `PublicQuestion` vs `Question` (the answer key never reaches the UI before reveal), `ScoringStrategy` (BRD 7: 100 + up to 50 speed bonus), `GameEngine` and `LocalGameEngine`.
- The engine moves between phases on `tick()`, comparing the injected `Clock` with the current deadline. A timer calls it in the app; tests advance a `FakeClock`.
- `LocalGameEngine` holds answer keys locally, so it grants no XP, coins or leaderboard score. Server-verified play comes with Firebase (M3 to M5).
- Questions come from a bundled **sample** bank (60 per language, 10 per category). Personal bests and question reports are kept in memory for now.

## Accounts and profile (M3)

- `features/auth`: `AuthRepository` (guest via anonymous auth, Google, link guest to Google, sign out, delete) with `FirebaseAuthRepository`. `SessionController` follows auth state, creates the starting profile on first sign-in and routes between onboarding and the app.
- `features/profile`: `users/{uid}` via `FirestoreProfileRepository`. Clients may change only name, avatar and locale; `firebase/firestore.rules` enforces that, with emulator tests in `firebase/rules-tests`.
- `core/config`: settings (language, theme, sound, music, haptics) persist on the device with `shared_preferences`; solo personal bests too.
- `AppServices` bundles every data source. Tests build it with fakes from `test/helpers/fakes.dart`.

## Multiplayer rooms (M4)

- `features/rooms/domain`: `Room`, `RoomMember`, `RoomsRepository`, and `RemoteGameEngine`, which projects the server's room state into the same `MatchState` the solo game uses. It sends answers (retrying while offline) and asks the server to advance once a deadline passes.
- `features/rooms/data`: `FirebaseRoomsRepository` calls the Cloud Functions and listens to `rooms/{id}` and its members. Every response carries the server time, which keeps `ServerSyncedClock` aligned.
- `RoomSessionController` lives while you are in a room and moves everyone between lobby, game and results as the server changes the phase.
- Run against local emulators with `--dart-define=USE_EMULATORS=true` (see `docs/firebase-setup.md`).

## Notes

- **Material import.** Flutter 3.47+ moved Material to `package:material_ui`, but GetX 4.7.x still uses `package:flutter/material.dart`, and the two define incompatible types. All code imports `lib/core/ui/material.dart`, so switching later is a one-line change once GetX supports `material_ui`.
- **Fonts** (Sora, IBM Plex Sans, IBM Plex Sans Arabic) are bundled under `assets/fonts/` with their OFL licenses.
