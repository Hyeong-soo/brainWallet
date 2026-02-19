# BrainWallet

> Memorize your BIP-39 mnemonic seed phrase using spaced repetition.

BrainWallet is an offline iOS app that helps you commit your 12-word cryptocurrency recovery phrase to long-term memory through scientifically-backed learning techniques.

## Why?

Your mnemonic seed phrase is the master key to your crypto assets. Writing it down creates a physical vulnerability. BrainWallet lets you **memorize** it instead — so the backup lives in your brain.

## Features

- **Spaced Repetition** — Ebbinghaus-based algorithm adapts to your learning pace
- **4 Quiz Types** — Fill-in-the-blank, position recall, full typing, and multiple choice
- **Phase-Based Learning** — Learn 3 words at a time, then integrate all 12
- **Word Introduction** — Card-flip animation introduces new words before quizzing
- **Biometric Auth** — Face ID / Touch ID required on every launch
- **Completely Offline** — Zero network calls, zero analytics, zero tracking
- **10 Languages** — BIP-39 word lists in English, Korean, Japanese, Chinese, Spanish, French, Italian, Portuguese, Czech, and more

## Security

BrainWallet is designed with security as a core principle:

| Feature | Implementation |
|---------|----------------|
| Mnemonic Storage | iOS Keychain (`kSecAttrAccessibleWhenUnlockedThisDeviceOnly`) |
| Authentication | Face ID / Touch ID on every launch |
| Background Protection | Content blur + memory clear on background transition |
| Screenshot Prevention | Secure text field overlay |
| Jailbreak Detection | Runtime check with user warning |
| Data Backup | Excluded from iCloud backup |
| Network | None — fully offline |

See [SECURITY.md](SECURITY.md) for the full security design and vulnerability reporting.

## Requirements

- iOS 17.0+
- Xcode 16.2+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## Build

```bash
# Install XcodeGen (if needed)
brew install xcodegen

# Clone and build
git clone https://github.com/your-username/brainWallet.git
cd brainWallet
make generate   # Generate .xcodeproj from project.yml
make build      # Build for iOS Simulator
```

## Test

```bash
make test-core  # Unit tests only (74 tests, fast)
make test       # Full suite: unit + UI tests (87 tests)
```

## Architecture

```
brainWallet/
├── Packages/BrainWalletCore/     # Pure Swift business logic (SPM)
│   ├── SpacedRepetitionEngine    # Ebbinghaus algorithm
│   ├── QuizEngine                # Question generation, 4 quiz types
│   ├── PhaseManager              # Phase 1-4 + Integration progression
│   ├── WordValidator             # BIP-39 word list validation
│   └── Models                    # MnemonicWord, WordProgress, etc.
│
├── BrainWalletApp/               # SwiftUI iOS app
│   ├── App/                      # Entry point, ContentView, AppState
│   ├── Features/
│   │   ├── Onboarding/           # Welcome, language, mnemonic input
│   │   ├── Learning/             # Session, quiz views, introduction
│   │   ├── Dashboard/            # Home screen with mastery overview
│   │   ├── Progress/             # Learning analytics
│   │   └── Settings/             # Notifications, privacy, data reset
│   ├── Infrastructure/
│   │   ├── Security/             # Keychain, biometric, jailbreak, blur
│   │   ├── Persistence/          # SwiftData entities
│   │   └── Notifications/        # Local notification scheduling
│   └── SharedUI/                 # Reusable components, theme (BW)
│
├── BrainWalletUITests/           # XCUITest suite (13 tests)
├── project.yml                   # XcodeGen project definition
└── Makefile                      # Build, test, clean commands
```

## How It Works

1. **Onboarding** — Enter your 12-word BIP-39 mnemonic (validated against official word lists)
2. **Phase Learning** — Words are grouped into 4 phases of 3 words each
3. **Word Introduction** — Each new phase starts with a card-flip preview
4. **Spaced Quizzes** — 4 quiz types test recall at increasing intervals
5. **Integration** — After mastering all phases, practice all 12 words together
6. **Mastery** — Track your progress until full memorization

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development setup and guidelines.

## Privacy

BrainWallet collects **zero data**. Everything stays on your device. See [PRIVACY_POLICY.md](PRIVACY_POLICY.md).

## License

[MIT](LICENSE)
