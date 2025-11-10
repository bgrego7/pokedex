# Repository Guidelines

## Project Structure & Module Organization
The main SwiftUI target lives in `Pokedex/` (`PokedexApp.swift`, `ContentView.swift`, `Item.swift`). Assets stay in `Pokedex/Assets.xcassets`; add new sets before use. Mirror the production layout inside `PokedexTests/` and `PokedexUITests/`, keeping fixtures next to the specs that consume them.

## Build, Test & Development Commands
Use Xcode 15+ or the CLI:
- `xed .` opens the project.
- `xcodebuild -scheme Pokedex -destination 'platform=iOS Simulator,name=iPhone 17' build` compiles against the chosen simulator.
- `xcodebuild test -scheme Pokedex -destination 'platform=iOS Simulator,name=iPhone 17'` runs unit + UI bundles.
- `xcodebuild clean -scheme Pokedex` clears derived data when builds misbehave. SwiftLint is not integrated; run personal linters manually.

## Coding Style & Naming Conventions
Follow Swift API design: four-space indentation, same-line braces, and concise extensions. Use UpperCamelCase types, lowerCamelCase members, and prefer `let` until mutation is required. Keep SwiftUI views lean, extracting helpers once bodies grow past ~20 lines, and organise related code with `// MARK:` pragmas.

## Testing Guidelines
Tests use XCTest. Name files/classes `{Subject}Tests` and methods `test_whenCondition_expectResult`. UI specs boot via `PokedexUITestsLaunchTests`, reset simulator state in `setUpWithError`, replace recorder output with explicit waits, and store fixtures beside the tests that read them.

## Commit & Pull Request Guidelines
Keep commit subjects under 60 characters and in the imperative mood (e.g., "Add list row skeleton"); squash fixups locally. PRs need a concise summary, media for UI changes, relevant issue links, and confirmation that `xcodebuild test -scheme Pokedex -destination 'platform=iOS Simulator,name=iPhone 17'` passed. Use Draft status until requirements are met.

## SwiftUI Architecture Insights
https://azamsharp.com/2023/02/28/building-large-scale-apps-swiftui.html
- Carve modules along domain boundaries or packages so teams can iterate independently while sharing reusable surfaces through SPM when it helps.
- Treat SwiftUI views as the view-model layer: hold shared state in observable Stores injected with `@EnvironmentObject`, and add new stores only when a genuine source of truth emerges.
- Keep presentation views dependency-light by fetching data in container screens, passing state downward, and reserving environment values for cross-cutting services like navigation or networking.
- Test behaviours, not plumbing: lean on Xcode Previews for simple view logic, prefer end-to-end scenarios with real dependencies, and mock only when external systems (e.g., payment gateways) require it.
- Use functions for @ViewBuilder instead of computed properties.
