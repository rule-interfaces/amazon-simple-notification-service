public import JSON

extension Amazon.SimpleNotificationService.Message {
    public struct Timestamp: RawRepresentable, Hashable, Sendable, JSON.Coded {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension Amazon.SimpleNotificationService.Message.Timestamp: CustomStringConvertible {
    public var description: String { rawValue }
}
