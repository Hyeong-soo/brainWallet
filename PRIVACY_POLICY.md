# Privacy Policy — BrainWallet

**Last updated: February 17, 2026**

## Overview

BrainWallet is an offline-only iOS application designed to help users memorize their BIP-39 mnemonic seed phrases using spaced repetition. We take your privacy and security extremely seriously.

## Data Collection

**We do not collect any data.** BrainWallet:

- Does NOT connect to the internet
- Does NOT use analytics or tracking SDKs
- Does NOT collect personal information
- Does NOT share data with third parties
- Does NOT contain advertisements

## Data Storage

All data is stored **locally on your device only**:

- **Mnemonic words**: Stored in the iOS Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` protection. This data never leaves your device and is protected by your device's hardware security.
- **Learning progress**: Stored locally using SwiftData (on-device database).
- **App settings**: Stored in UserDefaults (on-device).

## Biometric Authentication

BrainWallet uses Face ID / Touch ID to protect access to your mnemonic data. Biometric data is handled entirely by Apple's LocalAuthentication framework and is never accessed or stored by the app.

## Notifications

BrainWallet may send local notifications to remind you of optimal review times. These notifications are generated entirely on your device and do not require any server communication.

## Data Deletion

You can delete all app data at any time through Settings > Reset All Data within the app, or by uninstalling the application.

## Children's Privacy

BrainWallet is not directed at children under the age of 13.

## Changes to This Policy

We may update this Privacy Policy from time to time. Any changes will be reflected in the "Last updated" date above.

## Contact

If you have questions about this Privacy Policy, please open an issue on our GitHub repository.

---

**개인정보 처리방침 (한국어 요약)**

BrainWallet은 완전 오프라인 앱입니다. 인터넷 연결, 데이터 수집, 분석 도구, 광고를 사용하지 않습니다. 니모닉 단어는 기기의 Keychain에만 저장되며, 학습 기록은 기기 내부 데이터베이스에 저장됩니다. 모든 데이터는 기기를 벗어나지 않습니다.
