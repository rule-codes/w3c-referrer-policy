public import W3C

extension W3C.ReferrerPolicy {

    public static let headerName = "Referrer-Policy"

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

    public var headerValue: String { token }

    public static func headerValue(_ policies: some Swift.Sequence<Self>) -> String {
        policies.map(\.token).joined(separator: ", ")
    }
}

extension W3C.ReferrerPolicy {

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
