public import W3C

extension W3C {

    /// A referrer policy, W3C Referrer Policy § 3.
    ///
    /// The raw value is the policy's token as written in the `Referrer-Policy`
    /// header field and in the `referrerpolicy` attribute. The specification's
    /// empty-string value, no policy, is `nil` of `W3C.ReferrerPolicy?`.
    public enum ReferrerPolicy: String, Sendable, Hashable, CaseIterable {

        /// Send no referrer, § 3.1.
        case noReferrer = "no-referrer"

        /// Send the full URL, except from a TLS-protected request to one that is not, § 3.2.
        case noReferrerWhenDowngrade = "no-referrer-when-downgrade"

        /// Send the full URL to the same origin only, § 3.3.
        case sameOrigin = "same-origin"

        /// Send only the origin, § 3.4.
        case origin = "origin"

        /// Send only the origin, and nothing on a downgrade, § 3.5.
        case strictOrigin = "strict-origin"

        /// Send the full URL to the same origin and only the origin elsewhere, § 3.6.
        case originWhenCrossOrigin = "origin-when-cross-origin"

        /// Send the full URL to the same origin, only the origin elsewhere, and nothing on a downgrade, § 3.7.
        case strictOriginWhenCrossOrigin = "strict-origin-when-cross-origin"

        /// Send the full URL to every request, § 3.8.
        case unsafeURL = "unsafe-url"
    }
}

extension W3C.ReferrerPolicy {

    /// The policy's token, as written in a header field or an attribute.
    public var token: String { rawValue }

    /// The policy that `token` names, or `nil` when it names none.
    ///
    /// The match ignores ASCII case, as the header field's grammar does
    /// (§ 4.1, RFC 5234 § 2.3). Surrounding whitespace is not removed.
    public init?(token: some StringProtocol) {
        guard let policy = Self.allCases.first(where: { Self.equalIgnoringASCIICase($0.rawValue, token) }) else {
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

    private static func lower(_ byte: UInt8) -> UInt8 {
        (0x41...0x5A).contains(byte) ? byte | 0x20 : byte
    }
}
