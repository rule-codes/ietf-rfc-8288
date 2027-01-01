import Byte
import IETF_RFC_3986
import IETF_RFC_8288
import IETF_RFC_9110
import Testing

enum `IETF.RFC.8288.Link.Parse Tests` {}

extension `IETF.RFC.8288.Link.Parse Tests` {
    @Suite
    struct `RFC 8288 Link Parse Tests` {
        @Test
        func `Single next link`() throws {
            let links = try parse("<https://api.example.test/items?page=2>; rel=next")

            #expect(links.count == 1)
            #expect(links[0].target.value == "https://api.example.test/items?page=2")
            #expect(links[0].relations == [.next])
        }

        @Test
        func `Multiple values and field instances preserve order`() throws {
            let headers = IETF.RFC.`9110`.Message.Headers([
                try .init(
                    name: "Link",
                    value: "<https://example.test/1>; rel=first, <https://example.test/2>; rel=next"
                ),
                try .init(name: "Link", value: "<https://example.test/3>; rel=last"),
            ])

            let links = try IETF.RFC.`8288`.Link.Parse()(headers)

            #expect(
                links.map(\.target.value) == [
                    "https://example.test/1",
                    "https://example.test/2",
                    "https://example.test/3",
                ]
            )
            #expect(links[1].relations.contains(.next))
        }

        @Test
        func `Quoted delimiters and escapes remain parameter data`() throws {
            let links = try parse(
                #"</items?page=2>; rel="next prev"; title="a,b;c\\d"; x-extension=opaque; flag"#
            )

            #expect(links[0].target.value == "/items?page=2")
            #expect(links[0].relations.map(\.rawValue) == ["next", "prev"])
            #expect(links[0].parameters[1].value?.rawValue == #"a,b;c\d"#)

            #expect(links[0].parameters[2].name.rawValue == "x-extension")
            #expect(links[0].parameters[2].value?.rawValue == "opaque")
            #expect(links[0].parameters[3].value == nil)
        }

        @Test
        func `Token and quoted relations are equivalent`() throws {
            let token = try parse("</next>; rel=next")
            let quoted = try parse(#"</next>; rel="next""#)

            #expect(token[0].relations == quoted[0].relations)
        }

        @Test
        func `Only first relation parameter determines semantics`() throws {
            let links = try parse(#"</next>; rel="next"; REL=last"#)

            #expect(links[0].parameters.count == 2)
            #expect(links[0].relations == [.next])
        }

        @Test
        func `A link that cannot be read does not hide the others`() throws {
            let value = try IETF.RFC.`9110`.Field.Value(
                #"<https://a.test/1,2>; rel="canonical"; title="a, \"b", <ssh://git@a.test:b/c.git>; rel="alternate", , nonsense, </latest>; rel="latest-version""#
            )
            #expect(throws: IETF.RFC.`8288`.Link.Parse.Error.self) { try IETF.RFC.`8288`.Link.Parse()(value) }
            #expect(
                IETF.RFC.`8288`.Link.Parse().readable([value]).map(\.target.value) == ["https://a.test/1,2", "/latest"]
            )
            #expect(IETF.RFC.`8288`.Link.Parse().readable(IETF.RFC.`9110`.Message.Headers([])).isEmpty)
        }

        @Test
        func `Empty list members are ignored`() throws {
            let links = try parse(", , </next>; rel=next, ")

            #expect(links.count == 1)
        }

        @Test(
            arguments: [
                ("items?page=2>; rel=next", .expectedTarget),
                ("</1>; rel=next,;", .expectedTarget),
                ("<items?page=2; rel=next", .unterminatedTarget),
                ("<", .unterminatedTarget),
                ("</next>;", .invalidParameterName),
                ("</next>; =value", .invalidParameterName),
                ("</next>; title=", .invalidParameterValue),
                ("</next>; title=;", .invalidParameterValue),
                (#"</next>; title="unterminated"#, .invalidQuotedValue),
                (#"</next>; title=""#, .invalidQuotedValue),
                (#"</next>; title="a\"#, .invalidQuotedValue),
                (#"</next>; title="a\""#, .invalidQuotedValue),
                ("</next>; title=\"a\u{1}\"", .invalidQuotedValue),
                ("</next>; title=\"a\\\u{1}\"", .invalidQuotedValue),
                ("</next>; rel=next trailing", .trailingContent(Byte(bitPattern: 0x74))),
                ("</next>; rel", .invalidRelation("")),
                (#"</next>; rel="""#, .invalidRelation("")),
                (#"</next>; rel=" next""#, .invalidRelation(" next")),
                (#"</next>; rel="next ""#, .invalidRelation("next ")),
                (#"</next>; rel="next /item""#, .invalidRelation("next /item")),
            ] as [(String, IETF.RFC.`8288`.Link.Parse.Error)]
        )
        func `A malformed field names its fault`(_ value: String, error: IETF.RFC.`8288`.Link.Parse.Error) {
            #expect(throws: error) {
                try IETF.RFC.`8288`.Link.Parse()(IETF.RFC.`9110`.Field.Value(unchecked: value))
            }
        }

        @Test
        func `A target that is no URI reference is refused with the fault of RFC 3986`() throws {
            let fault = try #require(throws: IETF.RFC.`3986`.Error.self) {
                try IETF.RFC.`3986`.URI("https://example.test/{page}")
            }
            #expect(throws: IETF.RFC.`8288`.Link.Parse.Error.invalidTarget(fault)) {
                try parse("<https://example.test/{page}>; rel=next")
            }
        }

        @Test
        func `Spaces and tabs may stand around every delimiter`() throws {
            let links = try parse("</1>\t ;\t rel\t =\t next\t ,\t ,\t </2> ; title = \"a\"")

            #expect(links.map(\.target.value) == ["/1", "/2"])
            #expect(links[0].relations == [.next])
            #expect(links[1].parameters.map(\.value?.rawValue) == ["a"])
        }

        @Test(
            arguments: [
                (#""""#, ""),
                ("\"\t !#[]~é\"", "\t !#[]~é"),
                (#""\"\\\a""#, #""\a"#),
                ("\"\\\t\\ \\~\\é\"", "\t ~é"),
            ]
        )
        func `A quoted value is read without its quotes and escapes`(_ quoted: String, value: String) throws {
            let links = try parse("</next>; title=\(quoted); flag")

            #expect(links[0].parameters.map(\.value?.description) == [value, nil])
        }

        @Test
        func `A link without a relation has none, and a field without a link gives none`() throws {
            #expect(try parse("</next>").map(\.relations) == [[]])
            #expect(try parse("").isEmpty)
        }

        @Test(arguments: ["a", "z", "A", "Z", "a0", "a9", "a.b-c", "urn:x", "https://example.test/rel"])
        func `A relation is a registered name or a URI with a scheme`(_ relation: String) throws {
            #expect(try parse("</next>; rel=\"\(relation)\"")[0].relations.map(\.rawValue) == [relation])
        }

        @Test(arguments: ["@a", "[a", "`a", "{a", "0a", "a/b", "a@", "a["])
        func `A relation that is neither is refused`(_ relation: String) {
            #expect(throws: IETF.RFC.`8288`.Link.Parse.Error.invalidRelation(relation)) {
                try parse("</next>; rel=\"\(relation)\"")
            }
        }

        private func parse(_ rawValue: String) throws -> [IETF.RFC.`8288`.Link] {
            try IETF.RFC.`8288`.Link.Parse()(IETF.RFC.`9110`.Field.Value(rawValue))
        }
    }
}
