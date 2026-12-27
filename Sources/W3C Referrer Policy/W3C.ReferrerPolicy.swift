public import W3C

extension W3C {

    @frozen public enum ReferrerPolicy: String, Hashable, CaseIterable {

        case noReferrer = "no-referrer"

        case noReferrerWhenDowngrade = "no-referrer-when-downgrade"

        case sameOrigin = "same-origin"

        case origin = "origin"

        case strictOrigin = "strict-origin"

        case originWhenCrossOrigin = "origin-when-cross-origin"

        case strictOriginWhenCrossOrigin = "strict-origin-when-cross-origin"

        case unsafeURL = "unsafe-url"
    }
}

extension W3C.ReferrerPolicy {

    public var token: String { rawValue }

    public init?(token: some StringProtocol) {
        let text = String(token)
        let bytes = text.utf8.span
        for policy in Self.allCases where Self.isToken(policy.token, bytes) {
            self = policy
            return
        }
        return nil
    }
}

extension W3C.ReferrerPolicy {

    private static func isToken(_ token: String, _ bytes: Span<UInt8>) -> Bool {
        let token = token.utf8.span
        guard token.count == bytes.count else { return false }
        for index in token.indices where token[index] != lower(bytes[index]) {
            return false
        }
        return true
    }

    static func lower(_ byte: UInt8) -> UInt8 {
        (0x41...0x5A).contains(byte) ? byte | 0x20 : byte
    }
}
