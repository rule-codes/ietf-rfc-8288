import IETF_RFC_9110

extension IETF.RFC.`8288`.Link.Parameter {

    @frozen public struct Name: Hashable {
        public let rawValue: String

        public init(_ text: some StringProtocol) throws(Error) {
            let text = String(text)
            guard !text.isEmpty, text.utf8.allSatisfy(IETF.RFC.`9110`.Token.isTchar) else {
                throw .invalid(text)
            }
            self.rawValue = text
        }

        init(validated rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`8288`.Link.Parameter.Name {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.folded == rhs.folded
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(folded)
    }

    var folded: String {
        rawValue.lowercased()
    }

    public static let relation = Self(validated: "rel")
}

extension IETF.RFC.`8288`.Link.Parameter.Name: CustomStringConvertible {
    public var description: String { rawValue }
}
