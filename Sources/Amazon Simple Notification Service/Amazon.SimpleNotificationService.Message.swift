import Coder_Macros
public import JSON
public import JSON_Macros

extension Amazon.SimpleNotificationService {
    @Coded(nulls: .omitted)
    public struct Message: Hashable, Sendable, JSON.Coded {
        @Named("Type")
        public var kind: Kind
        @Named("MessageId")
        public var id: String
        @Named("TopicArn")
        public var topic: String
        @Named("Subject")
        public var subject: String?
        @Named("Message")
        public var body: String
        @Named("Timestamp")
        public var timestamp: Timestamp
        @Named("Token")
        public var token: String?
        @Named("SubscribeURL")
        public var subscribe: String?
        @Named("UnsubscribeURL")
        public var unsubscribe: String?
        @Named("SignatureVersion")
        public var version: Version
        @Named("Signature")
        public var signature: String
        @Named("SigningCertURL")
        public var certificate: String

        public init(
            kind: Kind,
            id: String,
            topic: String,
            subject: String? = nil,
            body: String,
            timestamp: Timestamp,
            token: String? = nil,
            subscribe: String? = nil,
            unsubscribe: String? = nil,
            version: Version,
            signature: String,
            certificate: String
        ) {
            self.kind = kind
            self.id = id
            self.topic = topic
            self.subject = subject
            self.body = body
            self.timestamp = timestamp
            self.token = token
            self.subscribe = subscribe
            self.unsubscribe = unsubscribe
            self.version = version
            self.signature = signature
            self.certificate = certificate
        }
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
