# Mahzen: notes for Copilot

Mahzen is a macOS (Apple Silicon) Wine launcher: a SwiftUI app in `app/` plus zsh scripts
in `engine/` that build its own Wine engine from the CrossOver 26.3 sources.

## Layout

- `app/project.yml`: XcodeGen spec (Swift 6, macOS 15+, no sandbox). Generate the project
  with `cd app && xcodegen generate`; do not hand-edit `Mahzen.xcodeproj`.
- `app/Mahzen/Store.swift`: `@MainActor @Observable` app state (engines, bottles, running processes).
- `app/Mahzen/Model/`: `Bottle`, `Engine`, `Paths` (all `Sendable` value types).
- `app/Mahzen/Wine/`: `WineRunner` (spawns wine), `Steam`, `ProgramScanner`.
- `app/Mahzen/Views/`: SwiftUI views.
- `app/Mahzen/Localizable.xcstrings`: English and Turkish strings.
- `engine/`: `fetch.sh` → `deps.sh` → `build-wine.sh` → `build-dxvk.sh` → `package.sh`.
- `engine/patches/`: Wine patches (LGPL), numbered, applied in order by `build-wine.sh`.

## Conventions

- Swift 6 strict concurrency: UI state on the main actor, models `Sendable`, no `@unchecked Sendable`
  to silence warnings.
- Every user-visible string is localized; add both `en` and `tr` entries to the string catalog.
  Turkish copy uses natural Turkish, not literal translation.
- Engine scripts are zsh with `set -euo pipefail`; use `${0:A:h}` for the script directory,
  keep downloads idempotent, and never require sudo.
- Apple's D3DMetal is proprietary: never commit it or anything extracted from it.
  `fetch.sh` downloads it, `package.sh` copies it only into the user's local engine.

## Limits

- The app and engine only build on macOS with Xcode 16+ and Rosetta 2. In a Linux environment,
  do not try to build them; check scripts with `zsh -n` (not ShellCheck: it does not parse zsh glob qualifiers
  such as `(N)`), and say in the PR what you could not verify.
