import SwiftUI
import BrainWalletCore

struct QuizResultView: View {
    let result: QuizResult
    let questionIndex: Int
    let totalQuestions: Int
    let onNext: () -> Void
    let onEnd: () -> Void

    private var isLastQuestion: Bool {
        questionIndex + 1 >= totalQuestions
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(result.isCorrect ? BW.success.opacity(0.15) : Color.red.opacity(0.15))
                    .frame(width: 120, height: 120)
                Image(systemName: result.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(result.isCorrect ? BW.success : .red)
            }

            Text(result.isCorrect
                 ? String(localized: "result.correct")
                 : String(localized: "result.incorrect"))
                .font(.system(size: 28, weight: .bold, design: .serif))
                .foregroundStyle(BW.textPrimary)

            if result.isCorrect {
                HStack(spacing: 8) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(BW.warning)
                    Text("+\(result.xpEarned) XP")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(BW.textPrimary)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(BW.warning.opacity(0.12))
                .clipShape(Capsule())
            } else {
                SecureView {
                    VStack(spacing: 8) {
                        Text("result.correct_answer")
                            .font(.system(size: 14))
                            .foregroundStyle(BW.textMuted)
                        ForEach(Array(result.question.correctAnswers.enumerated()), id: \.offset) { index, answer in
                            Text("\(result.question.targetPositions[index] + 1). \(answer)")
                                .font(.system(size: 15, design: .monospaced))
                                .foregroundStyle(BW.textPrimary)
                        }
                    }
                    .padding(16)
                    .background(BW.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(BW.border, lineWidth: 1)
                    )
                }
            }

            Text("result.time \(String(format: "%.1f", result.responseTime))")
                .font(.system(size: 13))
                .foregroundStyle(BW.textDim)

            Spacer()

            VStack(spacing: 12) {
                Button(action: onNext) {
                    if isLastQuestion {
                        Text("learn.session.viewresults")
                    } else {
                        Text("result.next.progress \(questionIndex + 2) \(totalQuestions)")
                    }
                }
                .buttonStyle(BWPrimaryButtonStyle())

                Button(action: onEnd) {
                    Text("result.end")
                        .font(.system(size: 14))
                        .foregroundStyle(BW.textMuted)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .background(BW.bg)
    }
}
