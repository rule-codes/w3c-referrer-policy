public import W3C

extension W3C {

    @frozen public enum ReferrerPolicy: String, Sendable, Hashable, CaseIterable {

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
        guard let policy = Self.allCases.first(where: { Self.equalIgnoringASCIICase($0.token, token) }) else {
            return nil
        }
        self = policy
    }
}

extension W3C.ReferrerPolicy {

    private static func equalIgnoringASCIICase(_ lhs: String, _ rhs: some StringProtocol) -> Bool {
        let lhs = lhs.utf8
        let rhs = rhs.utf8
        guard lhs.count == rhs.count else { return false }
        return zip(lhs, rhs).allSatisfy { lower($0) == lower($1) }
    }

    static func equalIgnoringASCIICase(_ lhs: String, _ rhs: Span<UInt8>) -> Bool {
        let lhs = lhs.utf8.span
        guard lhs.count == rhs.count else { return false }
        var index = 0
        while index < lhs.count {
            guard lower(lhs[index]) == lower(rhs[index]) else { return false }
            index += 1
        }
        return true
    }

    private static func lower(_ byte: UInt8) -> UInt8 {
        (0x41...0x5A).contains(byte) ? byte | 0x20 : byte
    }
}
