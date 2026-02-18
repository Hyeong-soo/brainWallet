import SwiftUI
import BrainWalletCore

struct WordIntroductionView: View {
    let words: [MnemonicWord]
    let onFinish: () -> Void

    @State private var currentIndex = 0
    @State private var isFlipped = false
    @State private var revealedCount = 0

    private var allRevealed: Bool {
        revealedCount >= words.count
    }

    var body: some View {
        VStack(spacing: 0) {
            headerSection
            Spacer()
            SecureView {
                cardSection
            }
            Spacer()
            progressDots
            bottomSection
        }
        .background(BW.bg)
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 4) {
            Text("learn.intro.title")
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundStyle(BW.textPrimary)
            Text("learn.intro.subtitle")
                .font(.system(size: 13))
                .foregroundStyle(BW.textMuted)
        }
        .padding(.top, 24)
    }

    // MARK: - Card

    private var cardSection: some View {
        ZStack {
            // Back face — word
            cardFace(isBack: true) {
                VStack(spacing: 12) {
                    Text("#\(words[currentIndex].position + 1)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(BW.textMuted)
                    Text(words[currentIndex].word)
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundStyle(BW.textPrimary)
                }
            }
            .rotation3DEffect(
                .degrees(isFlipped ? 0 : 180),
                axis: (x: 0, y: 1, z: 0)
            )
            .opacity(isFlipped ? 1 : 0)

            // Front face — position number
            cardFace(isBack: false) {
                VStack(spacing: 12) {
                    Image(systemName: "number")
                        .font(.system(size: 24))
                        .foregroundStyle(BW.accent)
                    Text("#\(words[currentIndex].position + 1)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(BW.textPrimary)
                    Text("learn.intro.tap")
                        .font(.system(size: 13))
                        .foregroundStyle(BW.textDim)
                }
            }
            .rotation3DEffect(
                .degrees(isFlipped ? -180 : 0),
                axis: (x: 0, y: 1, z: 0)
            )
            .opacity(isFlipped ? 0 : 1)
        }
        .frame(width: 260, height: 320)
        .onTapGesture {
            if !isFlipped {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    isFlipped = true
                }
                if revealedCount <= currentIndex {
                    revealedCount = currentIndex + 1
                }
            }
        }
    }

    private func cardFace<Content: View>(isBack: Bool, @ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(width: 260, height: 320)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(BW.card)
                    .shadow(color: BW.accent.opacity(isBack ? 0.15 : 0.05), radius: 20, y: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(isBack ? BW.accent.opacity(0.3) : BW.border, lineWidth: 1)
            )
    }

    // MARK: - Progress Dots

    private var progressDots: some View {
        HStack(spacing: 8) {
            ForEach(0..<words.count, id: \.self) { index in
                Circle()
                    .fill(index == currentIndex ? BW.accent : (index < revealedCount ? BW.accent.opacity(0.4) : BW.elevated))
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.vertical, 20)
    }

    // MARK: - Bottom

    private var bottomSection: some View {
        VStack(spacing: 12) {
            if allRevealed {
                Button(action: onFinish) {
                    Label(String(localized: "learn.intro.start"), systemImage: "play.fill")
                }
                .buttonStyle(BWPrimaryButtonStyle())
            } else {
                HStack(spacing: 16) {
                    if currentIndex > 0 {
                        Button {
                            goToPrevious()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(BW.textMuted)
                                .frame(width: 48, height: 48)
                                .background(BW.elevated)
                                .clipShape(Circle())
                        }
                    }

                    Button {
                        goToNext()
                    } label: {
                        HStack(spacing: 8) {
                            Text(isFlipped ? String(localized: "learn.intro.next") : String(localized: "learn.intro.tap"))
                                .font(.system(size: 16, weight: .semibold))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundStyle(isFlipped ? .white : BW.textMuted)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background {
                            if isFlipped {
                                BW.accentGradient
                            } else {
                                LinearGradient(colors: [BW.elevated, BW.elevated], startPoint: .leading, endPoint: .trailing)
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(!isFlipped)
                }
            }
        }
        .padding(.horizontal, 32)
        .padding(.bottom, 34)
    }

    // MARK: - Navigation

    private func goToNext() {
        guard isFlipped, currentIndex < words.count - 1 else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            isFlipped = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            currentIndex += 1
        }
    }

    private func goToPrevious() {
        guard currentIndex > 0 else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            isFlipped = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            currentIndex -= 1
            isFlipped = true
        }
    }
}
