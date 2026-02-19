# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in BrainWallet, please report it responsibly.

**Do NOT open a public GitHub issue for security vulnerabilities.**

Instead, please email: **security@brainwallet.app** (or open a private security advisory on GitHub)

### What to include

- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

### Response timeline

- **Acknowledgment**: Within 48 hours
- **Assessment**: Within 1 week
- **Fix release**: As soon as possible, depending on severity

## Security Design

BrainWallet is designed with security as a core principle:

### Data Protection
- **Mnemonic words** are stored in the iOS Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`
- **No network access** — the app is completely offline
- **No analytics, no tracking, no telemetry**

### Access Control
- Face ID / Touch ID biometric authentication required on every launch
- Auth gate re-engages when the app returns from background
- Sensitive data is cleared from memory on background transition

### Runtime Protection
- Screenshot and screen recording prevention via secure text field overlay
- Jailbreak detection with user warning
- Clipboard auto-clear after mnemonic input
- SwiftData files protected with `URLFileProtection.complete`
- Database files excluded from iCloud backup

### Build Security
- All UI testing bypass code is wrapped in `#if DEBUG` — stripped from release builds
- No hardcoded secrets or credentials in the codebase

## Supported Versions

| Version | Supported |
|---------|-----------|
| 1.0.x   | Yes       |
