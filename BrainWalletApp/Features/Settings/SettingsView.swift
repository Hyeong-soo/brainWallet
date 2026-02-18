import SwiftUI
import SwiftData
import BrainWalletCore

struct SettingsView: View {
    let appState: AppState
    @Environment(\.modelContext) private var modelContext
    @State private var showResetConfirm = false
    @State private var showResetFinal = false

    var body: some View {
        NavigationStack {
            ZStack {
                BW.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 0) {
                        settingsGroup {
                            settingsRow(
                                icon: "bell.badge",
                                iconColor: BW.accent,
                                title: String(localized: "settings.notifications.manage")
                            ) {
                                NavigationLink {
                                    NotificationSettingsView()
                                } label: {
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(BW.textDim)
                                }
                            }
                        }

                        settingsGroup {
                            settingsRow(
                                icon: "faceid",
                                iconColor: BW.success,
                                title: String(localized: "settings.security.biometric")
                            ) {
                                EmptyView()
                            }
                        }

                        settingsGroup {
                            settingsRow(
                                icon: "globe",
                                iconColor: BW.accentLight,
                                title: String(localized: "settings.language.wordlist")
                            ) {
                                Text(appState.selectedLanguage.displayName)
                                    .font(.system(size: 14))
                                    .foregroundStyle(BW.textMuted)
                            }
                        }

                        settingsGroup {
                            settingsRow(
                                icon: "trash",
                                iconColor: .red,
                                title: String(localized: "settings.data.reset")
                            ) {
                                EmptyView()
                            }
                            .onTapGesture { showResetConfirm = true }
                        }

                        settingsGroup {
                            settingsRow(
                                icon: "hand.raised",
                                iconColor: BW.accent,
                                title: String(localized: "settings.privacy")
                            ) {
                                EmptyView()
                            }
                            .onTapGesture {
                                if let url = URL(string: "https://tinted-jump-90a.notion.site/BrainWallet-Privacy-Policy-30aeba893f038039b0c0ded71af09159") {
                                    UIApplication.shared.open(url)
                                }
                            }

                            settingsRow(
                                icon: "questionmark.circle",
                                iconColor: BW.accent,
                                title: String(localized: "settings.support")
                            ) {
                                EmptyView()
                            }
                            .onTapGesture {
                                if let url = URL(string: "https://tinted-jump-90a.notion.site/BrainWallet-Customer-Support-30aeba893f038043a2cec6c7f3d18f98") {
                                    UIApplication.shared.open(url)
                                }
                            }

                            settingsRow(
                                icon: "info.circle",
                                iconColor: BW.textMuted,
                                title: String(localized: "settings.about.version")
                            ) {
                                Text("1.0.0")
                                    .font(.system(size: 14))
                                    .foregroundStyle(BW.textMuted)
                            }
                        }
                    }
                    .padding(.top, 8)
                }
            }
            .navigationTitle(String(localized: "tab.settings"))
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert(String(localized: "settings.reset.title"), isPresented: $showResetConfirm) {
                Button(String(localized: "common.cancel"), role: .cancel) {}
                Button(String(localized: "settings.reset.confirm"), role: .destructive) {
                    showResetFinal = true
                }
            } message: {
                Text("settings.reset.message")
            }
            .alert(String(localized: "settings.reset.final.title"), isPresented: $showResetFinal) {
                Button(String(localized: "common.cancel"), role: .cancel) {}
                Button(String(localized: "settings.reset.final.confirm"), role: .destructive) {
                    resetAllData()
                }
            } message: {
                Text("settings.reset.final.message")
            }
        }
    }

    // MARK: - Helpers

    private func settingsGroup<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background(BW.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(BW.border, lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
    }

    private func settingsRow<Trailing: View>(
        icon: String,
        iconColor: Color,
        title: String,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(iconColor)
                .frame(width: 32, height: 32)
                .background(iconColor.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(title)
                .font(.system(size: 15))
                .foregroundStyle(BW.textPrimary)

            Spacer()

            trailing()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func resetAllData() {
        try? appState.keychainService.deleteMnemonic()
        try? modelContext.delete(model: WordProgressEntity.self)
        try? modelContext.delete(model: QuizResultEntity.self)
        UserDefaults.standard.removeObject(forKey: "wordProgress")
        UserDefaults.standard.removeObject(forKey: "gamificationStats")
        UserDefaults.standard.removeObject(forKey: "isOnboardingComplete")
        appState.mnemonicWords = []
        appState.progress = []
        appState.gamificationStats = GamificationStats()
        appState.notificationService.cancelAllNotifications()
        UIPasteboard.general.items = []
    }
}

// MARK: - Notification Settings

struct NotificationSettingsView: View {
    @AppStorage("notificationFrequency") private var frequency = "normal"
    @AppStorage("quietHoursStart") private var quietStart = 22
    @AppStorage("quietHoursEnd") private var quietEnd = 8

    var body: some View {
        ZStack {
            BW.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    // Frequency Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("settings.notifications.frequency")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(BW.textMuted)
                            .kerning(0.5)

                        // Custom segmented control
                        HStack(spacing: 4) {
                            segmentButton("settings.notifications.aggressive", tag: "aggressive")
                            segmentButton("settings.notifications.normal", tag: "normal")
                            segmentButton("settings.notifications.minimal", tag: "minimal")
                        }
                        .padding(4)
                        .background(BW.elevated)
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                        Text("settings.notifications.frequency.desc")
                            .font(.system(size: 13))
                            .foregroundStyle(BW.textDim)
                    }
                    .padding(24)

                    Rectangle()
                        .fill(BW.elevated)
                        .frame(height: 1)

                    // Quiet Hours Section
                    VStack(alignment: .leading, spacing: 20) {
                        Text("settings.notifications.quiet")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(BW.textMuted)
                            .kerning(0.5)

                        Text("settings.notifications.quiet.desc")
                            .font(.system(size: 13))
                            .foregroundStyle(BW.textDim)

                        // Start time
                        timeRow(
                            icon: "moon.fill",
                            iconColor: BW.accentLight,
                            label: String(localized: "settings.notifications.quiet.start.label"),
                            value: $quietStart
                        )

                        // End time
                        timeRow(
                            icon: "sun.max.fill",
                            iconColor: BW.warning,
                            label: String(localized: "settings.notifications.quiet.end.label"),
                            value: $quietEnd
                        )

                        // Time visualization
                        HStack {
                            Spacer()
                            Text("\(quietStart):00 — \(quietEnd):00 (\(quietHoursDuration)h quiet)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(BW.accentLight)
                            Spacer()
                        }
                        .padding(.vertical, 10)
                        .background(BW.accent.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(BW.accent.opacity(0.2), lineWidth: 1)
                        )
                    }
                    .padding(24)

                    Spacer(minLength: 40)

                    // Info card
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(BW.accent)
                            Text("settings.notifications.info.title")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(BW.textPrimary)
                        }
                        Text("settings.notifications.info.body")
                            .font(.system(size: 13))
                            .foregroundStyle(BW.textDim)
                    }
                    .padding(20)
                    .background(BW.card)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(BW.elevated, lineWidth: 1)
                    )
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationTitle(String(localized: "settings.notifications"))
        .navigationBarTitleDisplayMode(.large)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func segmentButton(_ titleKey: LocalizedStringKey, tag: String) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                frequency = tag
            }
        } label: {
            Text(titleKey)
                .font(.system(size: 13, weight: frequency == tag ? .semibold : .medium))
                .foregroundStyle(frequency == tag ? .white : BW.textMuted)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(frequency == tag ? BW.accent : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    private func timeRow(icon: String, iconColor: Color, label: String, value: Binding<Int>) -> some View {
        HStack {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundStyle(iconColor)
                Text(label)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(BW.textPrimary)
            }
            Spacer()
            HStack(spacing: 12) {
                Button {
                    if value.wrappedValue > 0 { value.wrappedValue -= 1 }
                    else { value.wrappedValue = 23 }
                } label: {
                    Text("−")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(BW.textMuted)
                }
                Text(String(format: "%02d:00", value.wrappedValue))
                    .font(.system(size: 16, weight: .medium, design: .monospaced))
                    .foregroundStyle(BW.textPrimary)
                Button {
                    if value.wrappedValue < 23 { value.wrappedValue += 1 }
                    else { value.wrappedValue = 0 }
                } label: {
                    Text("+")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(BW.textMuted)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(BW.elevated)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(BW.border, lineWidth: 1)
            )
        }
    }

    private var quietHoursDuration: Int {
        if quietEnd >= quietStart {
            return quietEnd - quietStart
        }
        return (24 - quietStart) + quietEnd
    }
}
