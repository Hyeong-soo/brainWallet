import SwiftUI

struct StreakBadgeView: View {
    let streak: Int

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: streak > 0 ? "flame.fill" : "flame")
                .font(.system(size: 12))
                .foregroundStyle(streak > 0 ? BW.warning : BW.textDim)
            Text("\(streak) day streak")
                .font(.system(size: 12, weight: .medium).monospacedDigit())
                .foregroundStyle(BW.textSecondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(BW.card)
        .clipShape(Capsule())
        .overlay(
            Capsule().strokeBorder(BW.border, lineWidth: 1)
        )
    }
}
