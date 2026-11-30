# MindRush app (Flutter)

## Setup

Requires the Flutter stable SDK (developed with Flutter 3.50 / Dart 3.14).

```bash
flutter pub get
flutter run
```

## Everyday commands

| Command | What it does |
|---|---|
| `flutter analyze` | Static analysis (must report no issues). |
| `flutter test` | Unit and widget tests. |
| `flutter gen-l10n` | Regenerates `lib/core/l10n/generated/` after editing the ARB files. |
| `dart run tool/generate_tokens.dart` | Regenerates color and dimension tokens from `../design/` after a design update. |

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

## Notes

- **Material import.** Flutter 3.47+ moved Material to `package:material_ui`, but GetX 4.7.x still uses `package:flutter/material.dart`, and the two define incompatible types. All code imports `lib/core/ui/material.dart`, so switching later is a one-line change once GetX supports `material_ui`.
- **Fonts** (Sora, IBM Plex Sans, IBM Plex Sans Arabic) are bundled under `assets/fonts/` with their OFL licenses.
