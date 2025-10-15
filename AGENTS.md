# Repository Guidelines

## Project Structure & Module Organization
The SwiftUI target lives in `pokedex/`, with the entry point in `pokedexApp.swift`, shared models in `Item.swift`, and the primary view hierarchy in `ContentView.swift`. Images and colors belong in `pokedex/Assets.xcassets`; add new sets directly to the catalog before referencing them in code. Unit tests live in `pokedexTests/` and UI automation in `pokedexUITests/`; mirror the production folder layout inside each test target and keep fixtures beside the specs that use them.

## Build, Test & Development Commands
Use Xcode 15+ or the CLI for daily workflows:
- `xed .` opens the project in Xcode with the correct workspace settings.
- `xcodebuild -scheme pokedex -destination 'platform=iOS Simulator,name=iPhone 15' build` performs a clean compile against the current simulator runtime.
- `xcodebuild test -scheme pokedex -destination 'platform=iOS Simulator,name=iPhone 15'` runs both unit and UI bundles.
- `xcodebuild clean -scheme pokedex` resets derived data when you hit puzzling build artifacts. SwiftLint is not wired in; run any personal linters manually before committing.

## Coding Style & Naming Conventions
Follow Swift API Design Guidelines: four-space indentation, braces on the same line, and concise extensions. Name types with UpperCamelCase (`Item`), members with lowerCamelCase (`fetchItems`), and prefer `let` over `var` until mutation is required. Keep SwiftUI view structs lean, extracting modifiers into private helpers when they exceed ~20 lines. Use `// MARK:` pragmas to group related extensions and organise view models by feature module.

## Testing Guidelines
Tests rely on XCTest. Name files and classes using the `{Subject}Tests` pattern and describe scenarios with `test_whenCondition_expectResult`. UI specs launch through the utilities in `pokedexUITestsLaunchTests` and should reset simulator state in `setUpWithError`. Record new UI interactions with the Xcode recorder, then refactor to explicit waits; capture fixtures inside the appropriate test target.

## Commit & Pull Request Guidelines
Keep commit subjects under 60 characters and in the imperative mood (e.g., "Add list row skeleton"). Rewrite fixups before pushing. Each pull request should include a concise summary, screenshots or screen recordings for UI-facing changes, links to relevant issues, and confirmation that `xcodebuild test -scheme pokedex -destination 'platform=iOS Simulator,name=iPhone 15'` passed on your latest branch. Mark PRs as draft until the acceptance criteria are satisfied.
