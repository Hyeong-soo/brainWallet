import Foundation

public enum DifficultyLevel: Int, Codable, CaseIterable, Comparable, Sendable {
    case level1 = 1 // 빈칸 1개, 선택지 4개
    case level2 = 2 // 빈칸 2개, 선택지 제공
    case level3 = 3 // 빈칸 3개, 타이핑
    case level4 = 4 // 순서 맞추기 (3개)
    case level5 = 5 // N번째 단어 맞추기
    case level6 = 6 // 순서 맞추기 (12개)
    case level7 = 7 // 전체 타이핑

    public var baseXP: Int {
        rawValue * 10
    }

    public static func < (lhs: DifficultyLevel, rhs: DifficultyLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
