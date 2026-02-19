# Contributing to BrainWallet

Thank you for your interest in contributing to BrainWallet!

## Getting Started

### Prerequisites

- macOS 14.0+
- Xcode 16.2+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

### Setup

```bash
git clone https://github.com/your-username/brainWallet.git
cd brainWallet
make generate   # Generate Xcode project from project.yml
make build      # Build the app
make test       # Run all tests (unit + UI)
```

## How to Contribute

### Reporting Bugs

1. Check [existing issues](../../issues) to avoid duplicates
2. Use the **Bug Report** issue template
3. Include: iOS version, device model, steps to reproduce, expected vs actual behavior

### Suggesting Features

1. Open a **Feature Request** issue
2. Describe the use case and expected behavior
3. Consider security implications (this app handles sensitive mnemonic data)

### Submitting Pull Requests

1. Fork the repository
2. Create a feature branch: `git checkout -b feat/your-feature`
3. Make your changes
4. Run tests: `make test`
5. Commit with a descriptive message (see Commit Style below)
6. Push and open a Pull Request

### Commit Style

We use [Conventional Commits](https://www.conventionalcommits.org/):

```
feat: add new quiz type for word ordering
fix: prevent clipboard data leak on background
refactor: simplify spaced repetition algorithm
test: add unit tests for PhaseManager
docs: update README with architecture diagram
```

## Code Guidelines

### Architecture

- **BrainWalletCore** (Swift Package): Pure business logic, no UIKit/SwiftUI dependencies
- **BrainWalletApp**: SwiftUI views, infrastructure, and app lifecycle

### Patterns

- Use `@Observable` (iOS 17+) for view models
- Use SwiftData for persistence
- Keep views thin — logic belongs in view models or the core package

### Security Rules

Since BrainWallet handles BIP-39 mnemonic seed phrases:

- **Never** log mnemonic words or sensitive data
- **Never** store mnemonics outside the iOS Keychain
- **Never** add network calls or analytics
- **Always** clear sensitive data from memory when no longer needed
- **Always** wrap test bypass code in `#if DEBUG`

### Testing

- Unit tests go in `Packages/BrainWalletCore/Tests/`
- UI tests go in `BrainWalletUITests/`
- Run `make test-core` for fast unit test feedback
- Run `make test` for full suite including UI tests

## Code of Conduct

Be respectful and constructive. We're all here to build something useful together.
