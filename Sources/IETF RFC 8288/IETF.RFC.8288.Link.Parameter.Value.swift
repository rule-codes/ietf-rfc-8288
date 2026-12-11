extension IETF.RFC.`8288`.Link.Parameter {

    @frozen public struct Value: Hashable, Sendable {
        public let rawValue: String

        init(validated rawValue: String) {
            self.rawValue = rawValue
        }
    }
}
