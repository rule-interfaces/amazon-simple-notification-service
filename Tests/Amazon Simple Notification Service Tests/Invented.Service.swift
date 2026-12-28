import Amazon_Simple_Notification_Service
import Byte
import HTTP
import HTTP_Client
import IETF_RFC_3986
import IETF_RFC_4648
import IETF_RFC_5280
import IETF_RFC_7468
import IETF_RFC_8017
import IETF_RFC_9110
import ISO_8824_1
import ISO_8825_1
import TLS
import Testing

extension Invented {
    static let address = "https://sns.eu-west-1.amazonaws.com/SimpleNotificationService-invented.pem"
    static let issuer = "http://certificates.invalid/intermediate.der"

    actor Asked {
        var addresses: [String] = []

        func record(_ address: String) {
            addresses.append(address)
        }
    }

    static func client(serving pages: [String: [Byte]], recording asked: Asked) -> HTTP.Client {
        HTTP.Client { request throws(HTTP.Client.Error) in
            guard case .resource(let uri) = request.target else { throw .malformed }
            await asked.record(uri.value)
            guard let page = pages[uri.value] else { return IETF.RFC.`9110`.Message.Response(status: .notFound, content: nil) }
            return IETF.RFC.`9110`.Message.Response(status: .ok, content: page)
        }
    }

    static var pages: [String: [Byte]] {
        get throws {
            let der = try #require(IETF.RFC.`4648`.Base64.decode(intermediate.filter { $0 != "\n" }))
            return [address: Array(leaf.utf8).map { Byte($0) }, issuer: der]
        }
    }

    static func trust() throws -> TLS.Trust {
        try TLS.Trust(pem: Array(root.utf8))
    }

    static func time() throws -> IETF.RFC.`5280`.Time {
        .utcTime(try .init(year: 2030, month: 1, day: 1, hours: 0, minutes: 0, seconds: 0))
    }

    static func verifier(
        serving pages: [String: [Byte]]? = nil,
        recording asked: Asked = Asked()
    ) throws -> Amazon.SimpleNotificationService.Verifier {
        let time = try time()
        return Amazon.SimpleNotificationService.Verifier(
            client: client(serving: try pages ?? Self.pages, recording: asked),
            trust: try trust(),
            now: { time }
        )
    }

    static func signed(
        _ message: Amazon.SimpleNotificationService.Message,
        with hash: IETF.RFC.`8017`.Hash = .sha256
    ) throws -> Amazon.SimpleNotificationService.Message {
        let der = try #require(IETF.RFC.`4648`.Base64.decode(key.filter { $0 != "\n" }))
        let secret = try IETF.RFC.`8017`.PrivateKey(derEncoded: der.map(\.underlying))
        let text = try #require(message.signed)
        let signature = try #require(IETF.RFC.`8017`.RSASSA.PKCS1(hash).sign(Array(text.utf8), key: secret))
        var signed = message
        var encoded = ""
        IETF.RFC.`4648`.Base64.encode(signature.map { Byte($0) }, into: &encoded)
        signed.signature = encoded
        return signed
    }

    static func notification(
        subject: String? = "Invented",
        version: Amazon.SimpleNotificationService.Message.Version = .sha256
    ) -> Amazon.SimpleNotificationService.Message {
        Amazon.SimpleNotificationService.Message(
            kind: .notification,
            id: "00000000-0000-0000-0000-000000000001",
            topic: "arn:aws:sns:eu-west-1:000000000000:invented",
            subject: subject,
            body: "two\nlines",
            timestamp: .init(rawValue: "2030-01-01T00:00:00.000Z"),
            version: version,
            signature: "",
            certificate: address
        )
    }

    static func confirmation(_ kind: Amazon.SimpleNotificationService.Message.Kind) -> Amazon.SimpleNotificationService.Message {
        Amazon.SimpleNotificationService.Message(
            kind: kind,
            id: "00000000-0000-0000-0000-000000000002",
            topic: "arn:aws:sns:eu-west-1:000000000000:invented",
            body: "Confirm",
            timestamp: .init(rawValue: "2030-01-01T00:00:00.000Z"),
            token: "invented-token",
            subscribe: "https://sns.eu-west-1.amazonaws.com/?Action=ConfirmSubscription",
            version: .sha1,
            signature: "",
            certificate: address
        )
    }
}
