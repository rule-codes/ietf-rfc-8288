extension IETF.RFC.`8288`.Link.Parameter {

    @frozen public struct Value: Hashable, Sendable {
        public let rawValue: String

        init(validated rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`8288`.Link.Parameter.Value: CustomStringConvertible {
    public var description: String { rawValue }

    var relationTypes: [String]? {
        guard !rawValue.isEmpty, !rawValue.hasPrefix(" "), !rawValue.hasSuffix(" ") else {
            return nil
        }
        return rawValue.split(separator: " ").map { String($0) }
    }
}
