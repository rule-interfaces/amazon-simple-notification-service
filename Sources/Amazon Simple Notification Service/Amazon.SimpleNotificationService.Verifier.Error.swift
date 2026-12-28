public import HTTP
public import HTTP_Client
public import TLS

extension Amazon.SimpleNotificationService.Verifier {
    public enum Error: Swift.Error, Sendable {
        case message
        case address
        case unreachable(HTTP.Client.Error)
        case refused
        case unreadable
        case untrusted(TLS.Trust.Error)
        case signature
        case clock
    }
}
