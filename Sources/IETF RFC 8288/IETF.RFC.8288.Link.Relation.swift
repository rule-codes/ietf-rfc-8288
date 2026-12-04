extension IETF.RFC.`8288`.Link {

    public struct Relation: Hashable, Sendable {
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

    /// The text in lower case, which equality and hashing compare.
    var folded: String {
        rawValue.lowercased()
    }

    public static let next = Self(validated: "next")
}
