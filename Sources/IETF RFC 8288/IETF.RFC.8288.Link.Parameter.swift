extension IETF.RFC.`8288`.Link {

    @frozen public struct Parameter: Hashable {
        public let name: Name
        public let value: Value?

        public init(name: Name, value: Value? = nil) {
            self.name = name
            self.value = value
        }
    }
}

extension IETF.RFC.`8288`.Link.Parameter {
    func write(into text: inout [UInt8]) {
        text.append(contentsOf: name.description.utf8)
        guard let value else { return }
        text.append(0x3D)
        value.write(into: &text)
    }
}

extension IETF.RFC.`8288`.Link.Parameter: CustomStringConvertible {
    public var description: String {
        var text: [UInt8] = []
        write(into: &text)
        return String(decoding: text, as: UTF8.self)
    }
}
