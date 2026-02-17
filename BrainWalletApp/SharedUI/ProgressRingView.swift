import SwiftUI
import BrainWalletCore

struct ProgressRingView: View {
    let progress: [WordProgress]

    private var masteredCount: Int {
        progress.filter { $0.state == .mastered }.count
    }

    private var learningCount: Int {
        progress.filter {
            if case .learning = $0.state { return true }
            return false
        }.count
    }

    private var newCount: Int {
        12 - masteredCount - learningCount
    }

    var body: some View {
        HStack(spacing: 24) {
            // Ring
            ZStack {
                Circle()
                    .stroke(BW.elevated, lineWidth: 10)
                    .frame(width: 100, height: 100)

                Circle()
                    .trim(from: 0, to: CGFloat(masteredCount) / 12.0)
                    .stroke(BW.success, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 100, height: 100)
                    .rotationEffect(.degrees(-90))

                Circle()
                    .trim(
                        from: CGFloat(masteredCount) / 12.0,
                        to: CGFloat(masteredCount + learningCount) / 12.0
                    )
                    .stroke(BW.warning, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 100, height: 100)
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 2) {
                    Text("\(masteredCount)/12")
                        .font(.system(size: 24, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(BW.textPrimary)
                    Text("progress.mastered")
                        .font(.system(size: 10))
                        .foregroundStyle(BW.textMuted)
                }
            }

            // Legend
            VStack(alignment: .leading, spacing: 12) {
                legendRow(color: BW.success, label: String(localized: "progress.state.mastered"), count: masteredCount)
                legendRow(color: BW.warning, label: String(localized: "progress.state.learning"), count: learningCount)
                legendRow(color: BW.elevated, label: String(localized: "progress.state.new"), count: newCount)
            }
        }
        .padding(20)
    }

    private func legendRow(color: Color, label: String, count: Int) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(.system(size: 13))
                .foregroundStyle(BW.textSecondary)
            Spacer()
            Text("\(count)")
                .font(.system(size: 14, weight: .semibold).monospacedDigit())
                .foregroundStyle(BW.textPrimary)
        }
    }
}
