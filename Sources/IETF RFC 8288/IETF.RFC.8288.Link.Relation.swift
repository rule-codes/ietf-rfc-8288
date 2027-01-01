import Byte
import IETF_RFC_3986

extension IETF.RFC.`8288`.Link {

    @frozen public struct Relation: Hashable {
        public let rawValue: String

        public init(_ text: some StringProtocol) throws(Error) {
            let text = String(text)
            guard Self.isValid(text) else {
                throw .invalid(text)
            }
            self.rawValue = text
        }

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

    static func isValid(_ relation: String) -> Bool {
        let isLetter: (UInt8) -> Bool = { ($0 | 0x20) >= 0x61 && ($0 | 0x20) <= 0x7A }
        if let first = relation.utf8.first, isLetter(first),
            relation.utf8.dropFirst().allSatisfy({ isLetter($0) || ($0 >= 0x30 && $0 <= 0x39) || $0 == 0x2E || $0 == 0x2D })
        {
            return true
        }

        let uri: IETF.RFC.`3986`.URI
        do throws(IETF.RFC.`3986`.Error) {
            uri = try IETF.RFC.`3986`.URI(ascii: [Byte](utf8: relation))
        } catch {
            return false
        }
        return uri.scheme != nil
    }

    public static let next = Self(validated: "next")
}

extension IETF.RFC.`8288`.Link.Relation: CustomStringConvertible {
    public var description: String { rawValue }
}
