import Foundation

public enum WordPhase: Int, Codable, CaseIterable, Sendable {
    case phase1 = 1 // words 0-2
    case phase2 = 2 // words 3-5
    case phase3 = 3 // words 6-8
    case phase4 = 4 // words 9-11
    case integration = 5 // all 12 words

    public var wordPositions: [Int] {
        switch self {
        case .phase1: [0, 1, 2]
        case .phase2: [3, 4, 5]
        case .phase3: [6, 7, 8]
        case .phase4: [9, 10, 11]
        case .integration: Array(0...11)
        }
    }

    public var displayName: String {
        switch self {
        case .integration: "통합 복습"
        default: "Phase \(rawValue)"
        }
    }

    public var next: WordPhase? {
        WordPhase(rawValue: rawValue + 1)
    }
}
