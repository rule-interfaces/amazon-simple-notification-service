import Amazon_Simple_Notification_Service
import Byte
import IETF_RFC_8017
import TLS
import Testing

@Suite struct `Amazon.SimpleNotificationService.Verifier.verify Tests` {

    @Test
    func `signed messages of all three kinds are verified, and the certificates are fetched once`() async throws {
        let asked = Invented.Asked()
        let verifier = try Invented.verifier(recording: asked)
        try await verifier.verify(try Invented.signed(Invented.notification()))
        try await verifier.verify(try Invented.signed(Invented.notification(subject: nil, version: .sha1), with: .sha1))
        for kind in [Amazon.SimpleNotificationService.Message.Kind.subscriptionConfirmation, .unsubscribeConfirmation] {
            try await verifier.verify(try Invented.signed(Invented.confirmation(kind), with: .sha1))
        }
        #expect(await asked.addresses == [Invented.address, Invented.issuer])
    }

    @Test
    func `a verifier that is given no clock takes the machine's time`() async throws {
        let verifier = Amazon.SimpleNotificationService.Verifier(
            client: Invented.client(serving: try Invented.pages, recording: Invented.Asked()),
            trust: try Invented.trust()
        )
        try await verifier.verify(try Invented.signed(Invented.notification()))
    }

    @Test
    func `a changed message is refused`() async throws {
        let verifier = try Invented.verifier()
        var changed = try Invented.signed(Invented.notification())
        changed.body = "other"
        await #expect { try await verifier.verify(changed) } throws: { error in
            guard case .signature = error as? Amazon.SimpleNotificationService.Verifier.Error else { return false }
            return true
        }
    }

    @Test
    func `the version states the hash`() async throws {
        let verifier = try Invented.verifier()
        let mismatched = try Invented.signed(Invented.notification(version: .sha1), with: .sha256)
        await #expect(throws: Amazon.SimpleNotificationService.Verifier.Error.self) { try await verifier.verify(mismatched) }
    }

    @Test
    func `nothing is fetched for an address that is not Amazon's`() async throws {
        let asked = Invented.Asked()
        let verifier = try Invented.verifier(recording: asked)
        var message = try Invented.signed(Invented.notification())
        message.certificate = "https://certificates.invalid/a.pem"
        await #expect { try await verifier.verify(message) } throws: { error in
            guard case .address = error as? Amazon.SimpleNotificationService.Verifier.Error else { return false }
            return true
        }
        #expect(await asked.addresses.isEmpty)
    }

    @Test
    func `a certificate under a root that is not trusted is refused`() async throws {
        let time = try Invented.time()
        let verifier = Amazon.SimpleNotificationService.Verifier(
            client: Invented.client(serving: try Invented.pages, recording: Invented.Asked()),
            trust: TLS.Trust(anchors: []),
            now: { time }
        )
        let message = try Invented.signed(Invented.notification())
        await #expect { try await verifier.verify(message) } throws: { error in
            guard case .untrusted(.unknownIssuer) = error as? Amazon.SimpleNotificationService.Verifier.Error else {
                return false
            }
            return true
        }
    }

    @Test
    func `a certificate for another name is refused`() async throws {
        let address = "https://sns.cn-north-1.amazonaws.com.cn/a.pem"
        var pages = try Invented.pages
        pages[address] = pages[Invented.address]
        let verifier = try Invented.verifier(serving: pages)
        var message = try Invented.signed(Invented.notification())
        message.certificate = address
        await #expect { try await verifier.verify(message) } throws: { error in
            guard case .untrusted(.identity) = error as? Amazon.SimpleNotificationService.Verifier.Error else { return false }
            return true
        }
    }

    @Test
    func `an address that answers no certificate is refused`() async throws {
        let message = try Invented.signed(Invented.notification())
        let missing = try Invented.verifier(serving: [:])
        await #expect(throws: Amazon.SimpleNotificationService.Verifier.Error.self) { try await missing.verify(message) }
        let text = try Invented.verifier(serving: [Invented.address: Array("not a certificate".utf8).map { Byte($0) }])
        await #expect(throws: Amazon.SimpleNotificationService.Verifier.Error.self) { try await text.verify(message) }
    }

    @Test
    func `a verifier given no clock has a time to check the certificate at`() async throws {
        let verifier = Amazon.SimpleNotificationService.Verifier(
            client: Invented.client(serving: try Invented.pages, recording: Invented.Asked()),
            trust: TLS.Trust(anchors: [])
        )
        let message = try Invented.signed(Invented.notification())
        await #expect { try await verifier.verify(message) } throws: { error in
            guard case .untrusted = error as? Amazon.SimpleNotificationService.Verifier.Error else { return false }
            return true
        }
    }
}
