public import W3C

extension W3C.ReferrerPolicy {

    public static let headerName = "Referrer-Policy"

    public init?(headerValue: some StringProtocol) {
        let text = String(headerValue)
        let bytes = text.utf8.span
        var policy: Self?
        var pending = true
        var quoted = false
        var escaped = false
        for index in bytes.indices {
            let byte = bytes[index]
            if pending, !byte.isBlank, byte != .comma {
                pending = false
                policy = Self(elementAtStartOf: bytes.extracting(droppingFirst: index)) ?? policy
            }
            if quoted {
                quoted = escaped || byte != .quotationMark
                escaped = !escaped && byte == .reverseSolidus
            } else if byte == .comma {
                pending = true
            } else {
                quoted = byte == .quotationMark
            }
        }
        guard let policy else { return nil }
        self = policy
    }

    public var headerValue: String { token }

    @inlinable
    public static func headerValue(_ policies: some Swift.Sequence<Self>) -> String {
        var value = ""
        value.reserveCapacity(Int(UInt16(clamping: policies.underestimatedCount)) * 33)
        for policy in policies {
            if !value.isEmpty { value += ", " }
            value += policy.token
        }
        return value
    }
}

extension W3C.ReferrerPolicy {

    private init?(elementAtStartOf bytes: Span<UInt8>) {
        for policy in Self.allCases where Self.isElement(policy.token, atStartOf: bytes) {
            self = policy
            return
        }
        return nil
    }

    private static func isElement(_ token: String, atStartOf bytes: Span<UInt8>) -> Bool {
        let token = token.utf8.span
        guard token.count <= bytes.count else { return false }
        for index in token.indices where token[index] != lower(bytes[index]) {
            return false
        }
        let rest = bytes.extracting(token.count...)
        for index in rest.indices where !rest[index].isBlank {
            return rest[index] == .comma
        }
        return true
    }
}

extension UInt8 {
    fileprivate static let quotationMark = UInt8(ascii: "\"")
    fileprivate static let comma = UInt8(ascii: ",")
    fileprivate static let reverseSolidus = UInt8(ascii: "\\")

    fileprivate var isBlank: Bool {
        self == UInt8(ascii: " ") || self == UInt8(ascii: "\t")
    }
}
