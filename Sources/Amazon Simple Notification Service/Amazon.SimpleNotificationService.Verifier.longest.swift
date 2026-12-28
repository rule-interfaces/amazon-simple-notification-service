import Byte
import HTTP
import HTTP_Client
import IETF_RFC_1123
import IETF_RFC_3986
import IETF_RFC_5280
import IETF_RFC_7468
import IETF_RFC_8017
import IETF_RFC_9110
import IETF_RFC_9525
import ISO_8824_1
import ISO_8825_1
import TLS

extension Amazon.SimpleNotificationService.Verifier {
    static let longest = 4
    static let largest = 65536

    func chain(
        at address: Amazon.SimpleNotificationService.Certificate.Address
    ) async throws(Error) -> [IETF.RFC.`5280`.Certificate] {
        let bytes = try await fetch(address.uri)
        let blocks: [IETF.RFC.`7468`.Message]
        do throws(IETF.RFC.`7468`.Error) {
            blocks = try [IETF.RFC.`7468`.Message](ascii: bytes)
        } catch {
            throw .unreadable
        }
        var chain: [IETF.RFC.`5280`.Certificate] = []
        for block in blocks where block.label == .certificate {
            chain.append(try Self.certificate(block.contents))
        }
        guard !chain.isEmpty, chain.count <= Self.longest else { throw .unreadable }
        while true {
            do throws(Error) {
                _ = try check(chain, at: address)
                return chain
            } catch {
                guard case .untrusted(.unknownIssuer) = error, chain.count < Self.longest,
                    let next = chain.last.flatMap(Self.issuer)
                else { throw error }
                let der = try await fetch(next)
                chain.append(try Self.certificate(der.map(\.underlying)))
            }
        }
    }

    func check(
        _ chain: [IETF.RFC.`5280`.Certificate],
        at address: Amazon.SimpleNotificationService.Certificate.Address
    ) throws(Error) -> IETF.RFC.`8017`.Key {
        guard let time = now() else { throw .clock }
        var failure = TLS.Trust.Error.identity
        for name in address.names {
            let reference: IETF.RFC.`9525`.Reference
            do throws(IETF.RFC.`1123`.Domain.Error) {
                reference = .dns(try IETF.RFC.`1123`.Domain(name))
            } catch {
                continue
            }
            do throws(TLS.Trust.Error) {
                try trust.validate(chain, for: reference, at: time)
                return try Self.key(of: chain)
            } catch {
                failure = error
                guard case .identity = error else { break }
            }
        }
        throw .untrusted(failure)
    }

    static func key(of chain: [IETF.RFC.`5280`.Certificate]) throws(TLS.Trust.Error) -> IETF.RFC.`8017`.Key {
        guard let leaf = chain.first else { throw .empty }
        let info = leaf.tbsCertificate.subjectPublicKeyInfo
        guard info.algorithm.algorithm == IETF.RFC.`8017`.Identifier.rsaEncryption else { throw .unsupported }
        do throws(ISO.`8824`.`1`.Error) {
            return try IETF.RFC.`8017`.Key(derEncoded: Array(info.subjectPublicKey.bytes))
        } catch {
            throw .malformed(error)
        }
    }

    static func certificate(_ der: [UInt8]) throws(Error) -> IETF.RFC.`5280`.Certificate {
        do throws(ISO.`8824`.`1`.Error) {
            return try IETF.RFC.`5280`.Certificate(derEncoded: der)
        } catch {
            throw .unreadable
        }
    }

    static func issuer(of certificate: IETF.RFC.`5280`.Certificate) -> IETF.RFC.`3986`.URI? {
        let identifier = IETF.RFC.`5280`.AuthorityInformationAccess.extensionID
        guard let found = certificate.tbsCertificate.extensions.first(where: { $0.extnID == identifier }) else { return nil }
        let access: IETF.RFC.`5280`.AuthorityInformationAccess
        do throws(ISO.`8824`.`1`.Error) {
            access = try IETF.RFC.`5280`.AuthorityInformationAccess(found)
        } catch {
            return nil
        }
        for description in access.descriptions where description.accessMethod == IETF.RFC.`5280`.AccessDescription.ID.caIssuers {
            guard case .uniformResourceIdentifier(let location) = description.accessLocation else { continue }
            let text = String(decoding: location.bytes, as: UTF8.self)
            guard text.hasPrefix("http://") || text.hasPrefix("https://") else { continue }
            do throws(IETF.RFC.`3986`.Error) {
                return try IETF.RFC.`3986`.URI(text)
            } catch {
                continue
            }
        }
        return nil
    }

    private func fetch(_ uri: IETF.RFC.`3986`.URI) async throws(Error) -> [Byte] {
        let response: IETF.RFC.`9110`.Message.Response<[Byte]>
        do throws(HTTP.Client.Error) {
            response = try await client.send(IETF.RFC.`9110`.Message.Request(method: .get, target: .resource(uri)))
        } catch {
            throw .unreachable(error)
        }
        guard response.status == .ok, let content = response.content, content.count <= Self.largest else { throw .refused }
        return content
    }
}
