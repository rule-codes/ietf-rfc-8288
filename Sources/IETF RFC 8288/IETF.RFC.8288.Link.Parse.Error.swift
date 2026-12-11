public import Byte
public import IETF_RFC_3986

extension IETF.RFC.`8288`.Link.Parse {
    @frozen public enum Error: Swift::Error, Hashable, Sendable {
        case expectedTarget
        case invalidParameterName
        case invalidParameterValue
        case invalidQuotedValue
        case invalidRelation(String)
        case invalidTarget(IETF.RFC.`3986`.Error)
        case trailingContent(Byte)
        case unterminatedTarget
    }
}
