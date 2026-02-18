import SwiftUI

struct PositionRecallView: View {
    let position: Int
    let onSubmit: (String) -> Void

    @State private var answer = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 16) {
                Text("quiz.position.title")
                    .font(.system(size: 22, weight: .semibold, design: .serif))
                    .foregroundStyle(BW.textPrimary)

                Text("#\(position + 1)")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundStyle(BW.accent)

                Text("quiz.position.question \(position + 1)")
                    .font(.system(size: 16))
                    .foregroundStyle(BW.textMuted)
            }

            TextField(String(localized: "quiz.position.placeholder"), text: $answer)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textContentType(.none)
                .font(.system(size: 20, design: .monospaced))
                .foregroundStyle(BW.textPrimary)
                .multilineTextAlignment(.center)
                .padding(16)
                .background(BW.card)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(isFocused ? BW.accent : BW.border, lineWidth: 1.5)
                )
                .padding(.horizontal, 48)
                .focused($isFocused)

            Spacer()

            Button(action: { onSubmit(answer) }) {
                Text("common.submit")
            }
            .buttonStyle(BWPrimaryButtonStyle(disabled: answer.isEmpty))
            .disabled(answer.isEmpty)
            .padding(.horizontal, 24)
            .padding(.bottom, 34)
        }
        .background(BW.bg)
        .onAppear { isFocused = true }
    }
}
