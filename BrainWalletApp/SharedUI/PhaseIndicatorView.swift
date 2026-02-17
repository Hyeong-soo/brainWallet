import SwiftUI
import BrainWalletCore

struct PhaseIndicatorView: View {
    let currentPhase: WordPhase
    let progress: [WordProgress]
    let phaseManager: PhaseManager

    var body: some View {
        HStack(spacing: 8) {
            ForEach(WordPhase.allCases, id: \.self) { phase in
                let isUnlocked = phaseManager.isPhaseUnlocked(phase, progress: progress)
                let isCompleted = phaseManager.isPhaseCompleted(phase, progress: progress)
                let isCurrent = phase == currentPhase

                VStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(isCurrent ? BW.accent : BW.card)
                        .frame(width: 56, height: 56)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(isCurrent ? BW.accent : BW.border, lineWidth: 1)
                        )
                        .overlay {
                            if isCompleted {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(.white)
                            } else if !isUnlocked {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(BW.textDim)
                            } else {
                                Text(phase == .integration ? "★" : "\(phase.rawValue)")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(isCurrent ? .white : BW.textSecondary)
                            }
                        }

                    Text(phase.displayName)
                        .font(.system(size: 11))
                        .foregroundStyle(isCurrent ? BW.textPrimary : BW.textMuted)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}
