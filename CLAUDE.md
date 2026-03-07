# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & Test Commands

All builds and tests run through Xcode. There is no CLI build script — use `xcodebuild` or the Xcode GUI.

```bash
# Build (headless, for CI checks)
xcodebuild -project CalculatorApp.xcodeproj -scheme CalculatorApp -destination 'platform=iOS Simulator,name=iPhone 16' build

# Run all unit tests
xcodebuild -project CalculatorApp.xcodeproj -scheme CalculatorApp -destination 'platform=iOS Simulator,name=iPhone 16' test

# Run a single test method
xcodebuild -project CalculatorApp.xcodeproj -scheme CalculatorApp -destination 'platform=iOS Simulator,name=iPhone 16' test -only-testing:CalculatorAppTests/CalculatorEngineTests/testDivisionByZero
```

In Xcode: `Cmd+R` to run, `Cmd+U` to test, `Cmd+.` to stop.

## Architecture

**Pattern:** MVVM, SwiftUI, iOS 16+, zero third-party dependencies.

**Data flow:**
```
CalcButton tap → CalculatorViewModel.tap(_:)
                       ↓
              CalculatorEngine (static methods, pure math)
                       ↓
              @Published displayText / expressionText
                       ↓
              SwiftUI views re-render
```

**Key design decisions:**
- `CalculatorEngine` is a pure static struct — no state, fully unit-testable, uses `Decimal` type throughout to avoid floating-point rounding errors.
- `CalculatorViewModel` (`@MainActor`) owns all mutable state: current input string, pending LHS operand, pending operation, error flag, angle unit (DEG/RAD).
- Mode switching (Basic ↔ Scientific) is driven by `verticalSizeClass == .compact` (landscape detection) in `ContentView`, not a manual toggle.
- `CalcButton` is a single enum covering all button types (digits, basic ops, scientific ops). `ButtonCategory` controls colour — orange for operations/equals, grey variants for others.
- Input is capped at 15 characters. Errors set `hasError = true`; only AC clears error state.

**Files that matter most:**
- `Models/CalculatorEngine.swift` — all math logic; add new operations here first
- `ViewModels/CalculatorViewModel.swift` — `CalcButton` enum and all input/state handling
- `Views/ContentView.swift` — landscape/portrait switch, background colour

## Target & Signing

- Bundle ID: `com.dhiren.CalculatorApp`
- Development Team: `X3P8XQG66Q`
- Deployment target: iOS 16.0
- Swift version: 5.0 (not Swift 6 strict concurrency)
- Supports portrait + landscape on iPhone and iPad

## Git Workflow

Commit and push after every meaningful change to avoid losing work. Use descriptive commit messages.

```bash
git add <specific-files>          # stage only relevant files, never git add -A blindly
git commit -m "Short imperative summary

Optional detail line if needed."
git push
```

Commit milestones: after each bug fix, new feature, UI change, or config update. Never batch unrelated changes into one commit.

## Known Constraints

- `onChange(of:)` must use the single-closure iOS 16 form `{ newValue in }`, not the two-parameter iOS 17+ form `{ old, new in }`.
- `PrivacyInfo.xcprivacy` declares only `NSPrivacyAccessedAPICategoryPasteboard` (reason `1C1D.1`) — do not add network, location, or other API usage.
- The test file lives at `CalculatorApp/CalculatorAppTests/CalculatorEngineTests.swift`; the Xcode project references it via group path `CalculatorApp/CalculatorAppTests`.
