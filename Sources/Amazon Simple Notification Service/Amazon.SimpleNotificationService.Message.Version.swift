public import JSON

extension Amazon.SimpleNotificationService.Message {
    public enum Version: String, Hashable, Sendable, JSON.Coded {
        case sha1 = "1"
        case sha256 = "2"
    }
}
