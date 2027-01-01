public import IETF_RFC_3986

extension IETF.RFC.`8288` {

    @frozen public struct Link: Hashable {
        public let target: IETF.RFC.`3986`.URI
        public let parameters: [Parameter]
        public let relations: [Relation]
    }
}

extension IETF.RFC.`8288`.Link {
    public init(_ target: IETF.RFC.`3986`.URI, relations: [Relation], parameters: [Parameter] = []) {
        let others = parameters.filter { $0.name != .relation }
        let relation = Parameter(
            name: .relation,
            value: .init(validated: relations.lazy.map { $0.description }.joined(separator: " "))
        )
        self.init(
            target: target,
            parameters: relations.isEmpty ? others : [relation] + others,
            relations: relations
        )
    }
}

extension IETF.RFC.`8288`.Link {
    func write(into text: inout [UInt8]) {
        text.append(0x3C)
        text.append(contentsOf: target.value.utf8)
        text.append(0x3E)
        for parameter in parameters {
            text.append(contentsOf: [0x3B, 0x20])
            parameter.write(into: &text)
        }
    }
}

extension IETF.RFC.`8288`.Link: CustomStringConvertible {
    public var description: String {
        var text: [UInt8] = []
        write(into: &text)
        return String(decoding: text, as: UTF8.self)
    }
}
