extension IETF.RFC.`8288`.Link {

    @frozen public struct Relation: Hashable, Sendable {
        public let rawValue: String

        init(validated rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`8288`.Link.Relation {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.folded == rhs.folded
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(folded)
    }

    var folded: String {
        rawValue.lowercased()
    }

    public static let next = Self(validated: "next")
}
