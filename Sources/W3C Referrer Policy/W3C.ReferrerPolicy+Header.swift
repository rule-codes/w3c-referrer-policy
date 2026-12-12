public import W3C

extension W3C.ReferrerPolicy {

    public static let headerName = "Referrer-Policy"

    public init?(headerValue: some StringProtocol) {
        let text = String(headerValue)
        let bytes = text.utf8.span
        var policy: Self?
        var position = 0
        while true {
            let start = position
            while position < bytes.count, bytes[position] != .comma {
                if bytes[position] == .quotationMark {
                    Self.skipQuotedString(in: bytes, at: &position)
                } else {
                    position += 1
                }
            }
            if let known = Self(element: bytes.extracting(start..<position)) {
                policy = known
            }
            guard position < bytes.count else { break }
            position += 1
        }
        guard let policy else { return nil }
        self = policy
    }

    public var headerValue: String { token }

    @inlinable
    public static func headerValue(_ policies: some Swift.Sequence<Self>) -> String {
        var value = ""
        value.reserveCapacity(policies.underestimatedCount * 33)
        for policy in policies {
            if !value.isEmpty { value += ", " }
            value += policy.token
        }
        return value
    }
}

extension W3C.ReferrerPolicy {

    private init?(element: Span<UInt8>) {
        var start = 0
        var end = element.count
        while start < end, element[start] == .space || element[start] == .tab { start += 1 }
        while end > start, element[end - 1] == .space || element[end - 1] == .tab { end -= 1 }
        let trimmed = element.extracting(start..<end)
        for policy in Self.allCases where Self.equalIgnoringASCIICase(policy.token, trimmed) {
            self = policy
            return
        }
        return nil
    }

    private static func skipQuotedString(in bytes: Span<UInt8>, at position: inout Int) {
        position += 1
        while position < bytes.count {
            let byte = bytes[position]
            position += 1
            if byte == .reverseSolidus {
                if position >= bytes.count { return }
                position += 1
            } else if byte == .quotationMark {
                return
            }
        }
    }
}

extension UInt8 {
    fileprivate static let quotationMark = UInt8(ascii: "\"")
    fileprivate static let comma = UInt8(ascii: ",")
    fileprivate static let reverseSolidus = UInt8(ascii: "\\")
    fileprivate static let space = UInt8(ascii: " ")
    fileprivate static let tab = UInt8(ascii: "\t")
}
