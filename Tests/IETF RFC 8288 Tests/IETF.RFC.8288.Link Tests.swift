import IETF_RFC_3986
import IETF_RFC_8288
import IETF_RFC_9110
import Testing

@Suite
struct `IETF.RFC.8288.Link Tests` {
    @Test
    func `links are written as one field value and read back`() throws {
        let links = [
            IETF.RFC.`8288`.Link(
                try .init("https://example.test/items?page=3"),
                relations: [.next, try .init("last")]
            ),
            IETF.RFC.`8288`.Link(
                try .init("https://mirror.example.test/a.zip"),
                relations: [try .init("duplicate")],
                parameters: [
                    .init(name: try .init("geo"), value: try .init("jp")),
                    .init(name: try .init("title"), value: try .init(#"a,b;c\d "e""#)),
                    .init(name: try .init("flag")),
                ]
            ),
        ]
        let value = IETF.RFC.`9110`.Field.Value(links: links)

        #expect(
            value.text
                == #"<https://example.test/items?page=3>; rel="next last", <https://mirror.example.test/a.zip>; rel="duplicate"; geo="jp"; title="a,b;c\\d \"e\""; flag"#
        )
        #expect(try IETF.RFC.`8288`.Link.Parse()(value) == links)
    }

    @Test
    func `the relations of a link are the relations it was given`() throws {
        let link = IETF.RFC.`8288`.Link(
            try .init("/next"),
            relations: [.next],
            parameters: [.init(name: .relation, value: try .init("last"))]
        )
        #expect(link.description == #"</next>; rel="next""#)
        #expect(IETF.RFC.`8288`.Link(try .init("/next"), relations: []).description == "</next>")
    }

    @Test(arguments: ["latest-version", "next", "https://example.test/rel"])
    func `a relation is a registered name or a URI`(_ text: String) throws {
        #expect(try IETF.RFC.`8288`.Link.Relation(text).description == text)
    }

    @Test(arguments: ["", "two words", "1st", "a_b"])
    func `a text that is no relation is refused`(_ text: String) {
        #expect(throws: IETF.RFC.`8288`.Link.Relation.Error.invalid(text)) { try IETF.RFC.`8288`.Link.Relation(text) }
    }

    @Test
    func `a parameter holds only what the field can hold`() {
        #expect(throws: IETF.RFC.`8288`.Link.Parameter.Name.Error.invalid("")) { try IETF.RFC.`8288`.Link.Parameter.Name("") }
        #expect(throws: IETF.RFC.`8288`.Link.Parameter.Name.Error.invalid("a b")) { try IETF.RFC.`8288`.Link.Parameter.Name("a b") }
        #expect(throws: IETF.RFC.`8288`.Link.Parameter.Value.Error.invalid("a\r\nb")) { try IETF.RFC.`8288`.Link.Parameter.Value("a\r\nb") }
    }
}
