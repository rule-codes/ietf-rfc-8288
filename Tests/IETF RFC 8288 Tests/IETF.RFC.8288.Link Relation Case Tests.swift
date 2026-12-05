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
