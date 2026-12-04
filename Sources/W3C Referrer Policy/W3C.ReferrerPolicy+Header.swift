public import W3C

extension W3C.ReferrerPolicy {

    /// The name of the header field that delivers a policy, § 4.1.
    public static let headerName = "Referrer-Policy"

    /// The policy a `Referrer-Policy` field value sets, § 8.1.
    ///
    /// The value is split into elements at commas outside quoted strings, and
    /// each element loses surrounding spaces and tabs, as Fetch's "get, decode,
    /// and split" does. The last element that names a policy wins, so an older
    /// client can fall back to a policy it knows; elements that name none,
    /// quoted ones included, are ignored. A value with no known token sets no
    /// policy and returns `nil`.
    ///
    /// To combine several field lines, join their values with `,` first.
    public init?(headerValue: some StringProtocol) {
        var policy: Self?
        for element in Self.elements(of: String(headerValue)) {
            if let known = Self(token: element) {
                policy = known
            }
        }
        guard let policy else { return nil }
        self = policy
    }

    /// The `Referrer-Policy` field value that sets this policy.
    public var headerValue: String { token }

    /// The `Referrer-Policy` field value that lists `policies` in order.
    ///
    /// A client that knows the last policy uses it; one that does not falls
    /// back to the last one it knows. An empty list gives an empty value,
    /// which sets no policy.
    public static func headerValue(_ policies: some Swift.Sequence<Self>) -> String {
        policies.map(\.token).joined(separator: ", ")
    }
}

extension W3C.ReferrerPolicy {

    /// The elements of a field value, as Fetch's "get, decode, and split" gives them.
    ///
    /// Every delimiter is ASCII, and no byte of a multi-byte UTF-8 sequence is,
    /// so splitting the UTF-8 bytes gives the elements that splitting the code points gives.
    private static func elements(of value: String) -> [String] {
        let bytes = Array(value.utf8)
        var position = 0
        var elements: [String] = []
        var element: [UInt8] = []

        while true {
            while position < bytes.count, bytes[position] != .quotationMark, bytes[position] != .comma {
                element.append(bytes[position])
                position += 1
            }
            if position < bytes.count, bytes[position] == .quotationMark {
                element.append(contentsOf: quotedString(in: bytes, at: &position))
                if position < bytes.count { continue }
            } else if position < bytes.count {
                position += 1
            }
            elements.append(String(decoding: trimmingWhitespace(element[...]), as: UTF8.self))
            element = []
            if position >= bytes.count { return elements }
        }
    }

    /// The quoted string at `position`, quotes and backslashes kept,
    /// as Fetch's "collect an HTTP quoted string" gives it.
    private static func quotedString(
        in bytes: [UInt8],
        at position: inout Int
    ) -> ArraySlice<UInt8> {
        let start = position
        position += 1
        while position < bytes.count {
            let byte = bytes[position]
            position += 1
            if byte == .reverseSolidus {
                if position >= bytes.count { break }
                position += 1
            } else if byte == .quotationMark {
                break
            }
        }
        return bytes[start..<position]
    }

    private static func trimmingWhitespace(_ element: ArraySlice<UInt8>) -> ArraySlice<UInt8> {
        let isWhitespace: (UInt8) -> Bool = { $0 == .space || $0 == .tab }
        guard let start = element.firstIndex(where: { !isWhitespace($0) }),
            let end = element.lastIndex(where: { !isWhitespace($0) })
        else {
            return []
        }
        return element[start...end]
    }
}

extension UInt8 {
    fileprivate static let quotationMark = UInt8(ascii: "\"")
    fileprivate static let comma = UInt8(ascii: ",")
    fileprivate static let reverseSolidus = UInt8(ascii: "\\")
    fileprivate static let space = UInt8(ascii: " ")
    fileprivate static let tab = UInt8(ascii: "\t")
}
