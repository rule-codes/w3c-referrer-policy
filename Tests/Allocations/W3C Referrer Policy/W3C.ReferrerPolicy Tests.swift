#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import W3C_Referrer_Policy

    extension Allocations {
        static let policies: [W3C.ReferrerPolicy] = [.noReferrer, .strictOriginWhenCrossOrigin]

        @Test
        func `W3C.ReferrerPolicy.init(token:) finds a policy by its token`() {
            Self.record("W3C.ReferrerPolicy.init(token:)", expected: 0) {
                Benchmark.consume(W3C.ReferrerPolicy(token: "Strict-Origin"))
            }
        }

        @Test
        func `W3C.ReferrerPolicy.init(headerValue:) takes the last known policy`() {
            Self.record("W3C.ReferrerPolicy.init(headerValue:)", expected: 0) {
                Benchmark.consume(W3C.ReferrerPolicy(headerValue: "no-referrer, \"x\", origin"))
            }
        }

        @Test
        func `W3C.ReferrerPolicy.headerValue(_:) joins the tokens`() {
            // CEILING: the value is one string.
            Self.record("W3C.ReferrerPolicy.headerValue(_:)", expected: 1) {
                Benchmark.consume(W3C.ReferrerPolicy.headerValue(Self.policies))
            }
        }
    }
#endif
