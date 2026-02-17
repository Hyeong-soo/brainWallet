import Foundation

public enum ReviewInterval: Int, Codable, CaseIterable, Comparable, Sendable {
    case minutes20 = 0
    case hour1 = 1
    case day1 = 2
    case days3 = 3
    case week1 = 4
    case weeks2 = 5
    case month1 = 6

    public var timeInterval: TimeInterval {
        switch self {
        case .minutes20: 20 * 60
        case .hour1: 60 * 60
        case .day1: 24 * 60 * 60
        case .days3: 3 * 24 * 60 * 60
        case .week1: 7 * 24 * 60 * 60
        case .weeks2: 14 * 24 * 60 * 60
        case .month1: 30 * 24 * 60 * 60
        }
    }

    public var displayName: String {
        switch self {
        case .minutes20: "20분"
        case .hour1: "1시간"
        case .day1: "1일"
        case .days3: "3일"
        case .week1: "1주"
        case .weeks2: "2주"
        case .month1: "1개월"
        }
    }

    public var next: ReviewInterval? {
        ReviewInterval(rawValue: rawValue + 1)
    }

    public static func < (lhs: ReviewInterval, rhs: ReviewInterval) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
