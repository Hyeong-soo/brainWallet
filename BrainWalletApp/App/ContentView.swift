import SwiftUI
import SwiftData
import BrainWalletCore

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var appState = AppState()
    @State private var isAuthenticated = false
    @State private var isConfigured = false
    @State private var showJailbreakWarning = false

    #if DEBUG
    private var isUITesting: Bool {
        ProcessInfo.processInfo.arguments.contains("--skip-auth")
    }
    #else
    private var isUITesting: Bool { false }
    #endif

    var body: some View {
        Group {
            if !isConfigured {
                ZStack {
                    BW.bg.ignoresSafeArea()
                    ProgressView()
                        .tint(BW.accent)
                }
            } else if !appState.isOnboardingComplete {
                OnboardingView(appState: appState)
            } else if !isAuthenticated {
                AuthGateView {
                    Task {
                        let success = await appState.authService.authenticate()
                        if success {
                            appState.loadData()
                        }
                        isAuthenticated = success
                    }
                }
            } else {
                MainTabView(appState: appState)
            }
        }
        .blurOnBackground()
        .onAppear {
            appState.configure(modelContainer: modelContext.container)
            isConfigured = true
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("--uitesting") {
                appState.isOnboardingComplete = false
            }
            if isUITesting {
                setupTestData()
                isAuthenticated = true
            }
            #endif
            if JailbreakDetector.isJailbroken {
                showJailbreakWarning = true
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase != .active && appState.isOnboardingComplete {
                isAuthenticated = false
                appState.clearSensitiveData()
            }
        }
        .alert("Security Warning", isPresented: $showJailbreakWarning) {
            Button("OK") {}
        } message: {
            Text("This device appears to be jailbroken. Your mnemonic data may be at risk. Use this app on a secure device for maximum protection.")
        }
    }

    #if DEBUG
    private func setupTestData() {
        appState.isOnboardingComplete = true
        let testWords = ["abandon", "ability", "able", "about", "above",
                         "absent", "absorb", "abstract", "absurd", "abuse",
                         "access", "accident"]
        appState.mnemonicWords = testWords.enumerated().map {
            MnemonicWord(position: $0.offset, word: $0.element, language: .english)
        }
        appState.progress = appState.spacedRepetitionEngine.initializeProgress()
    }
    #endif
}

struct AuthGateView: View {
    let onAuthenticate: () -> Void

    var body: some View {
        ZStack {
            BW.bg.ignoresSafeArea()
            VStack(spacing: 24) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(BW.textDim)
                Text("auth.locked.title")
                    .font(.system(size: 22, weight: .bold, design: .serif))
                    .foregroundStyle(BW.textPrimary)
                Button(action: onAuthenticate) {
                    Label(String(localized: "auth.unlock"), systemImage: "faceid")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .background(BW.accentGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .shadow(color: BW.accent.opacity(0.3), radius: 12, y: 4)
                }
            }
        }
        .onAppear { onAuthenticate() }
    }
}

struct MainTabView: View {
    let appState: AppState
    @State private var selectedTab: Int

    init(appState: AppState) {
        self.appState = appState
        let args = ProcessInfo.processInfo.arguments
        if let idx = args.firstIndex(of: "--tab"), idx + 1 < args.count,
           let tab = Int(args[idx + 1]) {
            _selectedTab = State(initialValue: tab)
        } else {
            _selectedTab = State(initialValue: 0)
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView(appState: appState)
                .tabItem {
                    Label(String(localized: "tab.home"), systemImage: "house.fill")
                }
                .tag(0)
            LearningSessionView(appState: appState)
                .tabItem {
                    Label(String(localized: "tab.learn"), systemImage: "brain")
                }
                .tag(1)
            ProgressTabView(appState: appState)
                .tabItem {
                    Label(String(localized: "tab.progress"), systemImage: "chart.bar.fill")
                }
                .tag(2)
            SettingsView(appState: appState)
                .tabItem {
                    Label(String(localized: "tab.settings"), systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .tint(BW.accent)
    }
}
