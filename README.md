# ietf-rfc-8288

An independent implementation of IETF RFC 8288. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to read the links in an HTTP Link header, for example to follow next pages in a paginated API.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-8288", branch: "main")`
- `.product(name: "IETF RFC 8288", package: "ietf-rfc-8288")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 8288` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_8288

- `IETF.RFC.8288` (enum)
- `IETF.RFC.8288.Link` (struct)
- `IETF.RFC.8288.Link.Parameter` (struct)
- `IETF.RFC.8288.Link.Parameter.Name` (struct)
- `IETF.RFC.8288.Link.Parameter.Value` (struct)
- `IETF.RFC.8288.Link.Parse` (struct)
- `IETF.RFC.8288.Link.Parse.Error` (enum)
- `IETF.RFC.8288.Link.Relation` (struct)
