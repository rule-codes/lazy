# lazy

Use this package when you need to pass a computation around as a value and run it later, possibly more than once, including one that throws a typed error or produces a noncopyable value.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/lazy", branch: "main")`
- `.product(name: "Lazy", package: "lazy")`
- `.product(name: "Lazy Test Support", package: "lazy")`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

## Products

- `Lazy` (library)
- `Lazy Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Lazy

- `Lazy` (struct)

### Lazy_Test_Support

- `Lazy.Laws` (enum)

## Laws

- `Lazy.Laws.deferral(_:)`
- `Lazy.Laws.recovery(_:then:)`
- `Lazy.Laws.repetition(_:)`
- `Lazy.Laws.repetition(values:)`
- `Lazy.Laws.sharing(_:_:)`
