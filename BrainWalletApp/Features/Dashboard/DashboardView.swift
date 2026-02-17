import SwiftUI
import BrainWalletCore

struct DashboardView: View {
    let appState: AppState
    @State private var wordsNeedingReview: [WordProgress] = []

    var body: some View {
        ZStack {
            BW.bg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    statsRow
                    reviewCard
                    progressSection
                    phaseSection
                }
                .padding(.bottom, 100)
            }
            .scrollIndicators(.hidden)
        }
        .onAppear {
            wordsNeedingReview = appState.spacedRepetitionEngine.getWordsNeedingReview(from: appState.progress)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("BrainWallet")
                    .font(.system(size: 28, weight: .bold, design: .serif))
                    .foregroundStyle(BW.textPrimary)
                Text("dashboard.subtitle")
                    .font(.system(size: 13))
                    .foregroundStyle(BW.textMuted)
            }
            Spacer()
            Circle()
                .fill(BW.elevated)
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: "bell")
                        .font(.system(size: 16))
                        .foregroundStyle(BW.textSecondary)
                )
                .overlay(
                    Circle()
                        .strokeBorder(BW.border, lineWidth: 1.5)
                )
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: 12) {
            StreakBadgeView(streak: appState.gamificationStats.currentStreak)
            LevelBadgeView(
                level: appState.gamificationStats.level,
                xp: appState.gamificationStats.totalXP
            )
            Spacer()
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Review Card

    private var reviewCard: some View {
        Group {
            if !wordsNeedingReview.isEmpty {
                TodayReviewCard(count: wordsNeedingReview.count)
            } else {
                NoReviewCard()
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Progress

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("dashboard.mastery.title")
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundStyle(BW.textPrimary)

            ProgressRingView(progress: appState.progress)
                .bwCard()
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Phases

    private var phaseSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("dashboard.phase.title")
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundStyle(BW.textPrimary)

            PhaseIndicatorView(
                currentPhase: appState.phaseManager.currentPhase(from: appState.progress),
                progress: appState.progress,
                phaseManager: appState.phaseManager
            )
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Today Review Card

private struct TodayReviewCard: View {
    let count: Int

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("dashboard.review.title")
                    .font(.system(size: 20, weight: .semibold, design: .serif))
                    .foregroundStyle(.white)
                Text("dashboard.review.count \(count)")
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.7))
            }
            Spacer()
            Text("Start \(Image(systemName: "arrow.right"))")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(.white.opacity(0.2))
                .clipShape(Capsule())
        }
        .padding(20)
        .background(BW.accentGradient)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: BW.accent.opacity(0.3), radius: 16, y: 8)
    }
}

private struct NoReviewCard: View {
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("dashboard.review.title")
                    .font(.system(size: 20, weight: .semibold, design: .serif))
                    .foregroundStyle(BW.textPrimary)
                Text("dashboard.review.done")
                    .font(.system(size: 14))
                    .foregroundStyle(BW.textMuted)
            }
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 28))
                .foregroundStyle(BW.success)
        }
        .padding(20)
        .bwCard()
    }
}
