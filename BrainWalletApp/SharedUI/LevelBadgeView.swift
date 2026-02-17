import SwiftUI

struct LevelBadgeView: View {
    let level: Int
    let xp: Int

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "star.fill")
                .font(.system(size: 12))
                .foregroundStyle(BW.accentLight)
            Text("Lv.\(level)")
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
