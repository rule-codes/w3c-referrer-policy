import Testing

import W3C_Referrer_Policy

enum `W3C.ReferrerPolicy Tests` {}

extension `W3C.ReferrerPolicy Tests` {
    @Suite
    struct Token {

        @Test
        func `the eight tokens`() {
            #expect(
                W3C.ReferrerPolicy.allCases.map(\.token) == [
                    "no-referrer",
                    "no-referrer-when-downgrade",
                    "same-origin",
                    "origin",
                    "strict-origin",
                    "origin-when-cross-origin",
                    "strict-origin-when-cross-origin",
                    "unsafe-url",
                ]
            )
        }

        @Test(arguments: W3C.ReferrerPolicy.allCases)
        func `each token round trips`(policy: W3C.ReferrerPolicy) {
            #expect(W3C.ReferrerPolicy(token: policy.token) == policy)
        }

        @Test
        func `a token matches ignoring ASCII case`() {
            #expect(W3C.ReferrerPolicy(token: "No-Referrer") == .noReferrer)
            #expect(W3C.ReferrerPolicy(token: "UNSAFE-URL") == .unsafeURL)
        }

        @Test
        func `an unknown or empty token names no policy`() {
            #expect(W3C.ReferrerPolicy(token: "") == nil)
            #expect(W3C.ReferrerPolicy(token: "never") == nil)
            #expect(W3C.ReferrerPolicy(token: " origin") == nil)
            #expect(W3C.ReferrerPolicy(token: "origin-") == nil)
        }
    }
}

extension `W3C.ReferrerPolicy Tests` {
    @Suite
    struct Header {

        @Test
        func `the header name`() {
            #expect(W3C.ReferrerPolicy.headerName == "Referrer-Policy")
        }

        @Test(arguments: W3C.ReferrerPolicy.allCases)
        func `each policy round trips through the field`(policy: W3C.ReferrerPolicy) {
            #expect(policy.headerValue == policy.token)
            #expect(W3C.ReferrerPolicy(headerValue: policy.headerValue) == policy)
        }

        @Test
        func `the last known token wins`() {
            #expect(W3C.ReferrerPolicy(headerValue: "no-referrer, unsafe-url") == .unsafeURL)
            #expect(W3C.ReferrerPolicy(headerValue: "origin,strict-origin,same-origin") == .sameOrigin)
        }

        @Test
        func `unknown tokens are ignored`() {
            #expect(W3C.ReferrerPolicy(headerValue: "origin, future-policy") == .origin)
            #expect(W3C.ReferrerPolicy(headerValue: "unknown, no-referrer, other, , ") == .noReferrer)
            #expect(W3C.ReferrerPolicy(headerValue: "same-origin,\"origin\"") == .sameOrigin)
        }

        @Test
        func `whitespace around elements is ignored`() {
            #expect(W3C.ReferrerPolicy(headerValue: " \torigin \t") == .origin)
            #expect(W3C.ReferrerPolicy(headerValue: "no-referrer ,\tstrict-origin ") == .strictOrigin)
        }

        @Test
        func `a comma inside a quoted string does not split`() {
            #expect(W3C.ReferrerPolicy(headerValue: "\"x,origin,y\"") == nil)
            #expect(W3C.ReferrerPolicy(headerValue: "same-origin, \"a,\\\"origin\"") == .sameOrigin)
            #expect(W3C.ReferrerPolicy(headerValue: "\"unclosed, origin") == nil)
        }

        @Test
        func `characters outside ASCII split as code points do`() {
            #expect(W3C.ReferrerPolicy(headerValue: "origin, caf\u{E9}") == .origin)
            #expect(W3C.ReferrerPolicy(headerValue: "\u{1F600}, same-origin, \"\u{E9},\\\u{E9}origin\"") == .sameOrigin)
            #expect(W3C.ReferrerPolicy(headerValue: "\u{A0}origin") == nil)
        }

        @Test
        func `an empty field sets no policy`() {
            #expect(W3C.ReferrerPolicy(headerValue: "") == nil)
            #expect(W3C.ReferrerPolicy(headerValue: " ") == nil)
            #expect(W3C.ReferrerPolicy(headerValue: ",,") == nil)
        }

        @Test
        func `a field with only unknown tokens sets no policy`() {
            #expect(W3C.ReferrerPolicy(headerValue: "never, always") == nil)
        }

        @Test
        func `a list serializes in order and parses to its last policy`() {
            let policies: [W3C.ReferrerPolicy] = [.noReferrer, .strictOriginWhenCrossOrigin]
            let value = W3C.ReferrerPolicy.headerValue(policies)
            #expect(value == "no-referrer, strict-origin-when-cross-origin")
            #expect(W3C.ReferrerPolicy(headerValue: value) == .strictOriginWhenCrossOrigin)
        }

        @Test
        func `an empty list serializes to an empty field`() {
            let value = W3C.ReferrerPolicy.headerValue([])
            #expect(value.isEmpty)
            #expect(W3C.ReferrerPolicy(headerValue: value) == nil)
        }
    }
}

extension `W3C.ReferrerPolicy Tests`.Header {
    @Test
    func `a field sent as several lines is one value with the lines joined by commas`() {
        let lines = ["no-referrer, origin", "unsafe-url", "future-policy"]
        #expect(W3C.ReferrerPolicy(headerValue: lines.joined(separator: ",")) == .unsafeURL)
        #expect(W3C.ReferrerPolicy(headerValue: ["strict-origin", ""].joined(separator: ",")) == .strictOrigin)
    }

    @Test
    func `a backslash inside a quoted string takes the next character with it`() {
        #expect(W3C.ReferrerPolicy(headerValue: #""a\",origin,b""#) == nil)
        #expect(W3C.ReferrerPolicy(headerValue: #""a\\",origin"#) == .origin)
        #expect(W3C.ReferrerPolicy(headerValue: #"\",origin"#) == nil)
        #expect(W3C.ReferrerPolicy(headerValue: #"origin,"\"#) == .origin)
    }

    @Test
    func `a sequence that estimates its count far too low serializes in full`() {
        #expect(W3C.ReferrerPolicy.headerValue(Unestimated()) == "origin, unsafe-url")
    }
}

private struct Unestimated: Swift.Sequence {
    let underestimatedCount = Int.min

    func makeIterator() -> IndexingIterator<[W3C.ReferrerPolicy]> {
        [.origin, .unsafeURL].makeIterator()
    }
}
