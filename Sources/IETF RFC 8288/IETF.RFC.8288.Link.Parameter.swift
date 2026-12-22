extension IETF.RFC.`8288`.Link {

    @frozen public struct Parameter: Hashable {
        public let name: Name
        public let value: Value?
    }
}
