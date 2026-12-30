import Coder_Macros
public import JSON
public import JSON_Macros
public import Product_Macro

extension Amazon.SimpleNotificationService {
    @Coded(nulls: .omitted)
    @Memberwise
    public struct Message: Hashable, Sendable, JSON.Coded {
        @Named("Type")
        public var kind: Kind
        @Named("MessageId")
        public var id: String
        @Named("TopicArn")
        public var topic: String
        @Named("Subject")
        public var subject: String? = nil
        @Named("Message")
        public var body: String
        @Named("Timestamp")
        public var timestamp: Timestamp
        @Named("Token")
        public var token: String? = nil
        @Named("SubscribeURL")
        public var subscribe: String? = nil
        @Named("UnsubscribeURL")
        public var unsubscribe: String? = nil
        @Named("SignatureVersion")
        public var version: Version
        @Named("Signature")
        public var signature: String
        @Named("SigningCertURL")
        public var certificate: String
    }
}

extension Amazon.SimpleNotificationService.Message {
    public var signed: String? {
        let members: [(name: String, value: String?)]
        switch kind {
        case .notification:
            let titled: [(name: String, value: String?)] = subject.map { [("Subject", $0)] } ?? []
            members =
                [("Message", body), ("MessageId", id)] + titled
                + [("Timestamp", timestamp.description), ("TopicArn", topic), ("Type", kind.description)]

        case .subscriptionConfirmation, .unsubscribeConfirmation:
            members = [
                ("Message", body), ("MessageId", id), ("SubscribeURL", subscribe),
                ("Timestamp", timestamp.description), ("Token", token), ("TopicArn", topic), ("Type", kind.description),
            ]
        }
        var text = ""
        for (name, value) in members {
            guard let value else { return nil }
            if name != "Message", name != "Subject", value.utf8.contains(where: { $0 == 0x0A || $0 == 0x0D }) { return nil }
            text += name + "\n" + value + "\n"
        }
        return text
    }
}
