#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_8288
    import IETF_RFC_9110
    import Testing

    extension Allocations {
        @Test
        func `Parse one field value of one link`() throws {
            let parse = IETF.RFC.`8288`.Link.Parse()
            let value = try IETF.RFC.`9110`.Field.Value("<https://a.test/2>; rel=next")
            // CEILING: one link: the bytes of the value, its parameters and relations, and the URI of RFC 3986 its target parses to.
            Self.record("IETF.RFC.`8288`.Link.Parse.callAsFunction(_:)", expected: 40) {
                do { Benchmark.consume(try parse(value)) } catch {}
            }
        }

        @Test
        func `Parse field values of one link each`() throws {
            let parse = IETF.RFC.`8288`.Link.Parse()
            let values = [
                try IETF.RFC.`9110`.Field.Value("<https://a.test/2>; rel=next"),
                try IETF.RFC.`9110`.Field.Value("<https://a.test/9>; rel=last"),
            ]
            // CEILING: two links of one value each, and the array that joins them.
            Self.record("IETF.RFC.`8288`.Link.Parse.callAsFunction(_:)", expected: 82) {
                do { Benchmark.consume(try parse(values)) } catch {}
            }
        }

        @Test
        func `Parse the link fields of headers`() throws {
            let parse = IETF.RFC.`8288`.Link.Parse()
            let headers = IETF.RFC.`9110`.Message.Headers([try .init(name: "Link", value: "<https://a.test/2>; rel=next")])
            // CEILING: one link field read from the headers, then parsed as one value.
            Self.record("IETF.RFC.`8288`.Link.Parse.callAsFunction(_:)", expected: 42) {
                do { Benchmark.consume(try parse(headers)) } catch {}
            }
        }

        @Test
        func `Read the text of a parameter value`() throws {
            let links = try IETF.RFC.`8288`.Link.Parse()(IETF.RFC.`9110`.Field.Value("</2>; title=chapter"))
            let value = try #require(links.first?.parameters.first?.value)
            Self.record("IETF.RFC.`8288`.Link.Parameter.Value.description", expected: 0) {
                Benchmark.consume(value.description)
            }
        }
    }
#endif
