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
    public static func headerValue(_ policies: some Sequence<Self>) -> String {
        policies.map(\.token).joined(separator: ", ")
    }
}

extension W3C.ReferrerPolicy {

    /// The elements of a field value, as Fetch's "get, decode, and split" gives them.
    private static func elements(of value: String) -> [String] {
        let scalars = Array(value.unicodeScalars)
        var position = 0
        var elements: [String] = []
        var element = String.UnicodeScalarView()

        while true {
            while position < scalars.count, scalars[position] != "\"", scalars[position] != "," {
                element.append(scalars[position])
                position += 1
            }
            if position < scalars.count, scalars[position] == "\"" {
                element.append(contentsOf: quotedString(in: scalars, at: &position))
                if position < scalars.count { continue }
            } else if position < scalars.count {
                position += 1  // the comma
            }
            elements.append(trimmingWhitespace(String(element)))
            element = String.UnicodeScalarView()
            if position >= scalars.count { return elements }
        }
    }

    /// The quoted string at `position`, quotes and backslashes kept,
    /// as Fetch's "collect an HTTP quoted string" gives it.
    private static func quotedString(
        in scalars: [Unicode.Scalar],
        at position: inout Int
    ) -> ArraySlice<Unicode.Scalar> {
        let start = position
        position += 1
        while position < scalars.count {
            let scalar = scalars[position]
            position += 1
            if scalar == "\\" {
                if position >= scalars.count { break }
                position += 1
            } else if scalar == "\"" {
                break
            }
        }
        return scalars[start..<position]
    }

    private static func trimmingWhitespace(_ element: String) -> String {
        let isWhitespace: (Unicode.Scalar) -> Bool = { $0 == " " || $0 == "\t" }
        let scalars = element.unicodeScalars
        guard let start = scalars.firstIndex(where: { !isWhitespace($0) }),
            let end = scalars.lastIndex(where: { !isWhitespace($0) })
        else {
            return ""
        }
        return String(scalars[start...end])
    }
}
