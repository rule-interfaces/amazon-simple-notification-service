public import IETF_RFC_3986

extension Amazon.SimpleNotificationService.Certificate {
    public struct Address: Hashable, Sendable {
        public let uri: IETF.RFC.`3986`.URI
        public let region: String

        public init?(_ text: String) {
            guard text.hasPrefix("https://") else { return nil }
            let rest = text.dropFirst("https://".count)
            let host = String(rest.prefix { $0 != "/" })
            let path = rest.dropFirst(host.count)
            var labels = host.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
            let china = labels.last == "cn"
            if china { labels.removeLast() }
            guard labels.count == 4, labels[0] == "sns", labels[2] == "amazonaws", labels[3] == "com" else { return nil }
            let region = labels[1]
            let permitted = region.utf8.allSatisfy { (0x61...0x7A).contains($0) || (0x30...0x39).contains($0) || $0 == 0x2D }
            guard permitted, !region.isEmpty, region.hasPrefix("cn-") == china else { return nil }
            guard path.hasPrefix("/"), path.hasSuffix(".pem"), path.dropFirst().utf8.allSatisfy(Self.isPlain) else { return nil }
            do throws(IETF.RFC.`3986`.Error) {
                self.uri = try IETF.RFC.`3986`.URI(text)
            } catch {
                return nil
            }
            self.region = region
        }
    }
}

extension Amazon.SimpleNotificationService.Certificate.Address {
    private static func isPlain(_ byte: UInt8) -> Bool {
        switch byte {
        case 0x30...0x39, 0x41...0x5A, 0x61...0x7A, 0x2D, 0x2E, 0x5F: true
        default: false
        }
    }

    var names: [String] {
        if region.hasPrefix("cn-") { return ["sns-\(region).amazonaws.com.cn"] }
        if region.hasPrefix("us-gov-") { return ["sns-us-gov-west-1.amazonaws.com"] }
        return ["sns.amazonaws.com", "sns-signing.\(region).amazonaws.com"]
    }
}
