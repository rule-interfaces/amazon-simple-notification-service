import Byte
public import HTTP
public import HTTP_Client
import IETF_RFC_4648
public import IETF_RFC_5280
import IETF_RFC_8017
public import TLS

extension Amazon.SimpleNotificationService {
    public actor Verifier {
        let client: HTTP.Client
        let trust: TLS.Trust
        let now: @Sendable () -> IETF.RFC.`5280`.Time?
        var chains: [Certificate.Address: [IETF.RFC.`5280`.Certificate]] = [:]

        public init(
            client: HTTP.Client,
            trust: TLS.Trust,
            now: @escaping @Sendable () -> IETF.RFC.`5280`.Time? = TLS.Clock.now
        ) {
            self.client = client
            self.trust = trust
            self.now = now
        }
    }
}

extension Amazon.SimpleNotificationService.Verifier {
    public func verify(_ message: Amazon.SimpleNotificationService.Message) async throws(Error) {
        guard let text = message.signed else { throw .message }
        let hash: IETF.RFC.`8017`.Hash
        switch message.version {
        case .sha1: hash = .sha1
        case .sha256: hash = .sha256
        }
        guard let signature = IETF.RFC.`4648`.Base64.decode(message.signature) else { throw .message }
        guard let address = Amazon.SimpleNotificationService.Certificate.Address(message.certificate) else { throw .address }
        let key = try await key(at: address)
        let scheme = IETF.RFC.`8017`.RSASSA.PKCS1(hash)
        guard scheme.verify(signature.map(\.underlying), for: Array(text.utf8), key: key) else { throw .signature }
    }

    private func key(
        at address: Amazon.SimpleNotificationService.Certificate.Address
    ) async throws(Error) -> IETF.RFC.`8017`.Key {
        if let chain = chains[address] {
            do throws(Error) {
                return try check(chain, at: address)
            } catch {
                chains[address] = nil
            }
        }
        let chain = try await chain(at: address)
        let key = try check(chain, at: address)
        if chains.count >= 16 { chains.removeAll() }
        chains[address] = chain
        return key
    }
}
