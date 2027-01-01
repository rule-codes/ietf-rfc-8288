extension IETF.RFC.`8288`.Link.Parameter {

    @frozen public struct Value: Hashable {
        public let rawValue: String

        public init(_ text: some StringProtocol) throws(Error) {
            let text = String(text)
            guard text.utf8.allSatisfy(Self.isQuotable) else {
                throw .invalid(text)
            }
            self.rawValue = text
        }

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

extension IETF.RFC.`8288`.Link.Parameter.Value {
    static func isQuotable(_ octet: UInt8) -> Bool {
        switch octet {
        case 0x09, 0x20...0x7E, 0x80...: true
        default: false
        }
    }

    func write(into text: inout [UInt8]) {
        text.append(0x22)
        for octet in rawValue.utf8 {
            if octet == 0x22 || octet == 0x5C { text.append(0x5C) }
            text.append(octet)
        }
        text.append(0x22)
    }
}
