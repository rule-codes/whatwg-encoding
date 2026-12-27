# whatwg-encoding

Use this package when you have bytes and an encoding label, such as a charset parameter or a meta tag in an HTML page, and need the text the way a browser would read it.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/whatwg-encoding", branch: "main")`
- `.product(name: "WHATWG Encoding", package: "whatwg-encoding")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `WHATWG Encoding` (library)

## Traits

- `Multibyte`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### WHATWG_Encoding

- `WHATWG.Encoding` (enum)
- `WHATWG.Encoding.Encoding` (enum)
