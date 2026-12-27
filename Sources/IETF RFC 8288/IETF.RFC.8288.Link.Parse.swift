import Byte
import IETF_RFC_3986
public import IETF_RFC_9110

extension IETF.RFC.`8288`.Link {

    @frozen public struct Parse {
        public init() {}
    }
}

extension IETF.RFC.`8288`.Link.Parse {
    private static let field = IETF.RFC.`9110`.Field.Name(unchecked: "Link")

    public func callAsFunction(
        _ headers: IETF.RFC.`9110`.Message.Headers
    ) throws(Error) -> [IETF.RFC.`8288`.Link] {
        try self(headers[Self.field])
    }

    public func callAsFunction(
        _ values: [IETF.RFC.`9110`.Field.Value]
    ) throws(Error) -> [IETF.RFC.`8288`.Link] {
        var links: [IETF.RFC.`8288`.Link] = []
        for value in values {
            links.append(contentsOf: try self(value))
        }
        return links
    }

    public func callAsFunction(
        _ value: IETF.RFC.`9110`.Field.Value
    ) throws(Error) -> [IETF.RFC.`8288`.Link] {

        var input = ArraySlice([Byte](utf8: value.text))
        var links: [IETF.RFC.`8288`.Link] = []

        while true {
            input = input.drop { isWhitespace($0) || $0.bitPattern == 0x2C }
            guard !input.isEmpty else { return links }

            links.append(try link(&input))
            whitespace(&input)

            guard let next = input.popFirst() else { return links }
            guard next.bitPattern == 0x2C else {
                throw .trailingContent(next)
            }
        }
    }

    private func link(
        _ input: inout ArraySlice<Byte>
    ) throws(Error) -> IETF.RFC.`8288`.Link {
        guard input.popFirst()?.bitPattern == 0x3C else { throw .expectedTarget }

        let targetBytes = input.prefix { $0.bitPattern != 0x3E }
        input = input.dropFirst(targetBytes.count)
        guard input.popFirst() != nil else { throw .unterminatedTarget }

        let target: IETF.RFC.`3986`.URI
        do throws(IETF.RFC.`3986`.Error) {
            target = try IETF.RFC.`3986`.URI(ascii: targetBytes)
        } catch {
            throw .invalidTarget(error)
        }

        var parameters: [IETF.RFC.`8288`.Link.Parameter] = []
        while true {
            whitespace(&input)
            guard input.first?.bitPattern == 0x3B else { break }
            input = input.dropFirst()
            whitespace(&input)
            parameters.append(try parameter(&input))
        }

        return .init(
            target: target,
            parameters: parameters,
            relations: try relations(parameters)
        )
    }

    private func parameter(
        _ input: inout ArraySlice<Byte>
    ) throws(Error) -> IETF.RFC.`8288`.Link.Parameter {
        guard let nameBytes = token(&input) else { throw .invalidParameterName }
        let name = IETF.RFC.`8288`.Link.Parameter.Name(
            validated: String(decoding: nameBytes, as: UTF8.self)
        )

        whitespace(&input)
        guard input.first?.bitPattern == 0x3D else {
            return .init(name: name, value: nil)
        }
        input = input.dropFirst()
        whitespace(&input)

        let value: [Byte]
        if input.first?.bitPattern == 0x22 {
            guard let quoted = quotedString(&input) else { throw .invalidQuotedValue }
            value = quoted
        } else {
            guard let bytes = token(&input) else { throw .invalidParameterValue }
            value = Swift::Array(bytes)
        }
        return .init(
            name: name,
            value: .init(validated: String(decoding: value, as: UTF8.self))
        )
    }

    private func whitespace(_ input: inout ArraySlice<Byte>) {
        input = input.drop(while: isWhitespace)
    }

    private func isWhitespace(_ byte: Byte) -> Bool {
        byte.bitPattern == 0x20 || byte.bitPattern == 0x09
    }

    private func token(_ input: inout ArraySlice<Byte>) -> ArraySlice<Byte>? {
        let bytes = input.prefix { IETF.RFC.`9110`.Token.isTchar($0.bitPattern) }
        input = input.dropFirst(bytes.count)
        return bytes.isEmpty ? nil : bytes
    }

    private func quotedString(_ input: inout ArraySlice<Byte>) -> [Byte]? {
        input = input.dropFirst()
        var bytes: [Byte] = []
        while let byte = input.popFirst() {
            switch byte.bitPattern {
            case 0x22:
                return bytes

            case 0x5C:
                guard let escaped = input.popFirst(), quotedPair(escaped) else { return nil }
                bytes.append(escaped)

            case 0x09, 0x20, 0x21, 0x23...0x5B, 0x5D...0x7E, 0x80...:
                bytes.append(byte)

            default:
                return nil
            }
        }
        return nil
    }

    private func quotedPair(_ byte: Byte) -> Bool {
        switch byte.bitPattern {
        case 0x09, 0x20...0x7E, 0x80...: true
        default: false
        }
    }

    private func relations(
        _ parameters: [IETF.RFC.`8288`.Link.Parameter]
    ) throws(Error) -> [IETF.RFC.`8288`.Link.Relation] {
        guard let parameter = parameters.first(where: { $0.name == .relation }) else {
            return []
        }
        guard let value = parameter.value else {
            throw .invalidRelation("")
        }

        guard let types = value.relationTypes else {
            throw .invalidRelation(value.description)
        }

        var relations: [IETF.RFC.`8288`.Link.Relation] = []
        for relation in types {
            guard valid(relation) else {
                throw .invalidRelation(value.description)
            }
            relations.append(.init(validated: relation))
        }
        return relations
    }

    private func valid(_ relation: String) -> Bool {
        let bytes = [Byte](utf8: relation)
        guard let first = bytes.first?.bitPattern else { return false }
        let isLetter: (UInt8) -> Bool = { ($0 | 0x20) >= 0x61 && ($0 | 0x20) <= 0x7A }
        if isLetter(first),
            bytes.dropFirst().allSatisfy({
                let byte = $0.bitPattern
                return isLetter(byte) || (byte >= 0x30 && byte <= 0x39) || byte == 0x2E || byte == 0x2D
            })
        {
            return true
        }

        let uri: IETF.RFC.`3986`.URI
        do throws(IETF.RFC.`3986`.Error) {
            uri = try IETF.RFC.`3986`.URI(ascii: bytes)
        } catch {
            return false
        }
        return uri.scheme != nil
    }
}

extension IETF.RFC.`8288`.Link.Parse: Swift.Equatable {}
extension IETF.RFC.`8288`.Link.Parse: Swift.Hashable {}
