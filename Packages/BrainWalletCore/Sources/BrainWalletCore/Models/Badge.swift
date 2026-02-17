import Foundation

public enum Badge: String, Codable, CaseIterable, Sendable {
    case firstStep       // 첫 학습 세션 완료
    case phaseClear      // Phase 1 완료
    case halfWay         // 6개 단어 mastered
    case brainWallet     // 12개 단어 전체 mastered
    case perfectRecall   // 전체 타이핑 연속 3회 무실수
    case streak7Day      // 7일 연속 학습
    case streak30Day     // 30일 연속 학습
    case ironMemory      // 1개월 후 전체 무실수 복습

    public var displayName: String {
        switch self {
        case .firstStep: "First Step"
        case .phaseClear: "Phase Clear"
        case .halfWay: "Half Way"
        case .brainWallet: "Brain Wallet"
        case .perfectRecall: "Perfect Recall"
        case .streak7Day: "7-Day Streak"
        case .streak30Day: "30-Day Streak"
        case .ironMemory: "Iron Memory"
        }
    }

    public var description: String {
        switch self {
        case .firstStep: "첫 학습 세션을 완료했습니다"
        case .phaseClear: "Phase 1을 완료했습니다"
        case .halfWay: "6개 단어를 마스터했습니다"
        case .brainWallet: "12개 단어를 모두 마스터했습니다"
        case .perfectRecall: "전체 타이핑을 연속 3회 무실수로 완료했습니다"
        case .streak7Day: "7일 연속으로 학습했습니다"
        case .streak30Day: "30일 연속으로 학습했습니다"
        case .ironMemory: "1개월 후 전체 무실수 복습을 완료했습니다"
        }
    }

    public var iconName: String {
        switch self {
        case .firstStep: "star.fill"
        case .phaseClear: "flag.fill"
        case .halfWay: "chart.bar.fill"
        case .brainWallet: "brain.head.profile"
        case .perfectRecall: "checkmark.seal.fill"
        case .streak7Day: "flame.fill"
        case .streak30Day: "flame.circle.fill"
        case .ironMemory: "shield.fill"
        }
    }
}
