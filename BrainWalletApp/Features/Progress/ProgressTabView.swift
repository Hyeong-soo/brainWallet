import SwiftUI
import BrainWalletCore

struct ProgressTabView: View {
    let appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                BW.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        WordStatusGrid(progress: appState.progress)
                        BadgeCollectionView(stats: appState.gamificationStats)
                        StatsView(progress: appState.progress, stats: appState.gamificationStats)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle(String(localized: "tab.progress"))
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}

// MARK: - Word Status Grid

private struct WordStatusGrid: View {
    let progress: [WordProgress]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("progress.words.title")
                .font(.system(size: 18, weight: .semibold, design: .serif))
                .foregroundStyle(BW.textPrimary)
                .padding(.horizontal, 24)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 10) {
                ForEach(progress, id: \.wordPosition) { word in
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(colorForState(word.state))
                            .frame(width: 48, height: 48)
                            .overlay {
                                Text("\(word.wordPosition + 1)")
                                    .font(.system(size: 14, weight: .bold).monospacedDigit())
                                    .foregroundStyle(.white)
                            }
                        Text(labelForState(word.state))
                            .font(.system(size: 10))
                            .foregroundStyle(BW.textDim)
                    }
                }
            }
            .padding(.horizontal, 24)
        }
    }

    private func colorForState(_ state: LearningState) -> Color {
        switch state {
        case .new: BW.textDim
        case .learning: BW.warning
        case .reviewing: BW.accent
        case .mastered: BW.success
        }
    }

    private func labelForState(_ state: LearningState) -> String {
        switch state {
        case .new: String(localized: "progress.state.new")
        case .learning: String(localized: "progress.state.learning")
        case .reviewing: String(localized: "progress.state.reviewing")
        case .mastered: String(localized: "progress.state.mastered")
        }
    }
}

// MARK: - Badge Collection

struct BadgeCollectionView: View {
    let stats: GamificationStats

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("progress.badges.title")
                .font(.system(size: 18, weight: .semibold, design: .serif))
                .foregroundStyle(BW.textPrimary)
                .padding(.horizontal, 24)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                ForEach(Badge.allCases, id: \.self) { badge in
                    let isUnlocked = stats.unlockedBadges.contains(badge)
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(isUnlocked ? BW.accent.opacity(0.15) : BW.card)
                            .frame(width: 56, height: 56)
                            .overlay {
                                Image(systemName: badge.iconName)
                                    .font(.system(size: 22))
                                    .foregroundStyle(isUnlocked ? BW.accent : BW.textDim)
                            }
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .strokeBorder(isUnlocked ? BW.accent.opacity(0.3) : BW.border, lineWidth: 1)
                            )
                        Text(badge.displayName)
                            .font(.system(size: 10))
                            .foregroundStyle(isUnlocked ? BW.textSecondary : BW.textDim)
                            .lineLimit(1)
                    }
                }
            }
            .padding(.horizontal, 24)
        }
    }
}

// MARK: - Stats

struct StatsView: View {
    let progress: [WordProgress]
    let stats: GamificationStats

    private var overallAccuracy: Double {
        let total = progress.reduce(0) { $0 + $1.correctCount + $1.incorrectCount }
        guard total > 0 else { return 0 }
        let correct = progress.reduce(0) { $0 + $1.correctCount }
        return Double(correct) / Double(total) * 100
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("progress.stats.title")
                .font(.system(size: 18, weight: .semibold, design: .serif))
                .foregroundStyle(BW.textPrimary)
                .padding(.horizontal, 24)

            HStack(spacing: 12) {
                StatCard(title: String(localized: "progress.stats.accuracy"),
                         value: String(format: "%.0f%%", overallAccuracy),
                         icon: "target",
                         color: BW.success)
                StatCard(title: String(localized: "progress.stats.streak"),
                         value: "\(stats.longestStreak)",
                         icon: "flame.fill",
                         color: BW.warning)
                StatCard(title: String(localized: "progress.stats.xp"),
                         value: "\(stats.totalXP)",
                         icon: "star.fill",
                         color: BW.accent)
            }
            .padding(.horizontal, 24)
        }
    }
}

private struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 18, weight: .bold).monospacedDigit())
                .foregroundStyle(BW.textPrimary)
            Text(title)
                .font(.system(size: 10))
                .foregroundStyle(BW.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(BW.card)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(BW.border, lineWidth: 1)
        )
    }
}
