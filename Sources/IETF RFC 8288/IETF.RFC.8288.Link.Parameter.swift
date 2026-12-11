extension IETF.RFC.`8288`.Link {

    @frozen public struct Parameter: Hashable, Sendable {
        public let name: Name
        public let value: Value?
    }
}
