# w3c-referrer-policy

Use this package when you write or read the `Referrer-Policy` header field, or name a referrer policy anywhere else, as W3C Referrer Policy defines it. `W3C.ReferrerPolicy` is the policy, one case per token. Write a field value with `headerValue` (one policy) or `W3C.ReferrerPolicy.headerValue(_:)` (a fallback list), under the name `W3C.ReferrerPolicy.headerName`. Read one with `W3C.ReferrerPolicy(headerValue:)`, and a single token, such as a `referrerpolicy` attribute value, with `W3C.ReferrerPolicy(token:)`. The package does not decide what referrer a request sends; that is the "determine request's referrer" algorithm of the specification, which needs URLs and origins.

## Laws

- The eight cases are the eight tokens of § 3: `no-referrer`, `no-referrer-when-downgrade`, `same-origin`, `origin`, `strict-origin`, `origin-when-cross-origin`, `strict-origin-when-cross-origin` and `unsafe-url`. The raw value and `token` are the token. The specification's ninth value, the empty string, means no policy and is `nil` of `W3C.ReferrerPolicy?`.
- `init(token:)` matches a whole token and ignores ASCII case, as the field's ABNF does (RFC 5234 § 2.3) and as an enumerated attribute does. It does not remove whitespace. Each token round trips: `W3C.ReferrerPolicy(token: policy.token) == policy`.
- `init(headerValue:)` follows § 8.1. The value splits at each comma outside a quoted string, and each element loses surrounding spaces and tabs, as Fetch's "get, decode, and split" does. The last element that names a policy wins. Elements that name none are ignored: unknown tokens, empty elements and quoted strings. A value in which no element names a policy, the empty value included, gives `nil`.
- A field sent as several lines is one value with the lines joined by `,`. Join them before you call `init(headerValue:)`.
- `headerValue(_:)` writes the tokens in order, separated by `, `. A client that knows the last one uses it; an older client falls back to the last one it knows (§ 11.1). Reading the result gives the last policy of the list. An empty list writes an empty value, which sets no policy.
- The 2017 Recommendation and the current Fetch standard name different defaults for a request with no policy, so the package names no default.
