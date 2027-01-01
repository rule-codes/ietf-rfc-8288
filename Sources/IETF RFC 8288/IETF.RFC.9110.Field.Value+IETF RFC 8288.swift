public import IETF_RFC_9110

extension IETF.RFC.`9110`.Field.Value {
    public init(links: [IETF.RFC.`8288`.Link]) {
        var text: [UInt8] = []
        for link in links {
            if !text.isEmpty { text.append(contentsOf: [0x2C, 0x20]) }
            link.write(into: &text)
        }
        self.init(unchecked: String(decoding: text, as: UTF8.self))
    }
}
