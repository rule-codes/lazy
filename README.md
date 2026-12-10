# lazy

Use this package when you need to pass a computation around as a value and run it later, possibly more than once, including one that throws a typed error or produces a noncopyable value.

Class: atom.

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

## Laws

- `Lazy.Laws.deferral(_:)`
- `Lazy.Laws.recovery(_:then:)`
- `Lazy.Laws.repetition(_:)`
- `Lazy.Laws.repetition(values:)`
- `Lazy.Laws.sharing(_:_:)`
