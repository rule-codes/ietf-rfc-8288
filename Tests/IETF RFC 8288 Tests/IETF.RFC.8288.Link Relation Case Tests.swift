import IETF_RFC_8288
import IETF_RFC_9110
import Testing

enum `IETF.RFC.8288.Link Relation Case Tests` {}

extension `IETF.RFC.8288.Link Relation Case Tests` {
    @Suite
    struct `Link relation case` {
        @Test(arguments: ["Next", "NEXT", "nExT"])
        func `a registered relation type is case-insensitive`(_ rel: String) throws {
            let links = try IETF.RFC.`8288`.Link.Parse()(IETF.RFC.`9110`.Field.Value("<https://a.test/2>; rel=\(rel)"))
            #expect(links.first?.relations == [.next])
        }

        @Test
        func `an extension relation URI still parses`() throws {
            let links = try IETF.RFC.`8288`.Link.Parse()(IETF.RFC.`9110`.Field.Value(#"<https://a.test/2>; rel="https://example.com/rel/Item""#))
            #expect(links.first?.relations.count == 1)
        }

        @Test(arguments: ["N_ext", "Ne/xt", "-next"])
        func `malformed relation types are still refused`(_ rel: String) {
            #expect(throws: IETF.RFC.`8288`.Link.Parse.Error.self) {
                try IETF.RFC.`8288`.Link.Parse()(IETF.RFC.`9110`.Field.Value("<https://a.test/2>; rel=\"\(rel)\""))
            }
        }
    }
}

extension `IETF.RFC.8288.Link Relation Case Tests`.`Link relation case` {
    @Test
    func `relation types and parameter names that differ in case are one member of a set`() throws {
        let value = try IETF.RFC.`9110`.Field.Value("<https://a.test/2>; rel=next; title=a, <https://a.test/3>; rel=NEXT; TITLE=b")
        let links = try IETF.RFC.`8288`.Link.Parse()(value)
        #expect(Set(links.flatMap(\.relations)).count == 1)
        #expect(Set(links.flatMap(\.parameters).map(\.name)).count == Set(links[0].parameters.map(\.name)).count)
    }

    @Test
    func `relation types and parameter names that differ in their letters are two members of a set`() throws {
        let links = try IETF.RFC.`8288`.Link.Parse()(IETF.RFC.`9110`.Field.Value(#"</2>; rel="next prev"; title=a"#))
        #expect(Set(links.flatMap(\.relations)).count == 2)
        #expect(Set(links.flatMap(\.parameters).map(\.name)).count == 2)
    }
}
