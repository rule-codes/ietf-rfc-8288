public import IETF_RFC_3986

extension IETF.RFC.`8288` {

    @frozen public struct Link: Hashable, Sendable {
        public let target: IETF.RFC.`3986`.URI
        public let parameters: [Parameter]
        public let relations: [Relation]
    }
}
