public import JSON

extension Amazon.SimpleNotificationService.Message {
    public enum Kind: String, Hashable, Sendable, JSON.Coded {
        case notification = "Notification"
        case subscriptionConfirmation = "SubscriptionConfirmation"
        case unsubscribeConfirmation = "UnsubscribeConfirmation"
    }
}

extension Amazon.SimpleNotificationService.Message.Kind: CustomStringConvertible {
    public var description: String { rawValue }
}
