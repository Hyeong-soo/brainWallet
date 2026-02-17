import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var appState = AppState()
    @State private var isAuthenticated = false
    @State private var isConfigured = false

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
                        isAuthenticated = await appState.authService.authenticate()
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
            if appState.isOnboardingComplete {
                appState.loadData()
            }
        }
    }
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

    var body: some View {
        TabView {
            DashboardView(appState: appState)
                .tabItem {
                    Label(String(localized: "tab.home"), systemImage: "house.fill")
                }
            LearningSessionView(appState: appState)
                .tabItem {
                    Label(String(localized: "tab.learn"), systemImage: "brain")
                }
            ProgressTabView(appState: appState)
                .tabItem {
                    Label(String(localized: "tab.progress"), systemImage: "chart.bar.fill")
                }
            SettingsView(appState: appState)
                .tabItem {
                    Label(String(localized: "tab.settings"), systemImage: "gearshape.fill")
                }
        }
        .tint(BW.accent)
    }
}
