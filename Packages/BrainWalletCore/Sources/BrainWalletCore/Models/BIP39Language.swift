import Foundation

public enum BIP39Language: String, Codable, CaseIterable, Sendable {
    case english
    case japanese
    case korean
    case spanish
    case chineseSimplified = "chinese_simplified"
    case chineseTraditional = "chinese_traditional"
    case french
    case italian
    case czech
    case portuguese

    public var displayName: String {
        switch self {
        case .english: "English"
        case .japanese: "日本語"
        case .korean: "한국어"
        case .spanish: "Español"
        case .chineseSimplified: "中文简体"
        case .chineseTraditional: "中文繁體"
        case .french: "Français"
        case .italian: "Italiano"
        case .czech: "Čeština"
        case .portuguese: "Português"
        }
    }

    public var fileName: String {
        rawValue
    }
}
