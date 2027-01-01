# Contributing to FitForm

## Development Setup

1. Clone the repository
2. Open `Package.swift` in Xcode or run `swift build`
3. For Xcode project generation, install [XcodeGen](https://github.com/yonaskolb/XcodeGen) and run `xcodegen generate`

## Architecture

FitForm follows MVVM with protocol-oriented dependency injection:

- **Models** — Data structures and SwiftData entities
- **Services** — Business logic behind protocols for testability
- **ViewModels** — `@Observable` classes orchestrating services
- **Views** — SwiftUI views consuming ViewModels

## Code Style

- Follow [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/)
- Use SwiftLint (configuration in `.swiftlint.yml`)
- Write Swift Testing `@Test` functions, not XCTest
- Use structured logging via `AppLogger`

## Pull Requests

1. Create a feature branch from `main`
2. Write tests for new functionality
3. Ensure `swift build` and `swift test` pass
4. Submit PR with clear description
