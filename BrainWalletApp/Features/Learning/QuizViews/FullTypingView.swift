import SwiftUI

struct FullTypingView: View {
    let onSubmit: ([String]) -> Void

    @State private var words: [String] = Array(repeating: "", count: 12)
    @FocusState private var focusedField: Int?

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text("quiz.fulltyping.title")
                    .font(.system(size: 22, weight: .semibold, design: .serif))
                    .foregroundStyle(BW.textPrimary)
                Text("quiz.fulltyping.subtitle")
                    .font(.system(size: 13))
                    .foregroundStyle(BW.textMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)

            ScrollView {
                LazyVStack(spacing: 6) {
                    ForEach(0..<12, id: \.self) { index in
                        HStack(spacing: 12) {
                            Text("\(index + 1)")
                                .font(.system(size: 12, weight: .bold).monospacedDigit())
                                .foregroundStyle(BW.textMuted)
                                .frame(width: 24)

                            TextField("...", text: $words[index])
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .textContentType(.none)
                                .font(.system(size: 15, design: .monospaced))
                                .foregroundStyle(BW.textPrimary)
                                .focused($focusedField, equals: index)
                                .onSubmit {
                                    if index < 11 {
                                        focusedField = index + 1
                                    }
                                }

                            if !words[index].isEmpty {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(BW.success.opacity(0.6))
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(BW.card)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding(.horizontal, 16)
            }

            Button(action: { onSubmit(words) }) {
                Text("common.submit")
            }
            .buttonStyle(BWPrimaryButtonStyle(disabled: !allFilled))
            .disabled(!allFilled)
            .padding(.horizontal, 24)
            .padding(.bottom, 34)
            .padding(.top, 8)
        }
        .background(BW.bg)
        .onAppear { focusedField = 0 }
    }

    private var allFilled: Bool {
        words.allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }
}
