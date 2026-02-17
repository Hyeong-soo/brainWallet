import Foundation

public protocol DateProviding: Sendable {
    var now: Date { get }
}

public struct SystemDateProvider: DateProviding, Sendable {
    public var now: Date { Date() }
    public init() {}
}
