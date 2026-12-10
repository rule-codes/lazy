public import Lazy

extension Lazy where Value: ~Copyable {

    @frozen
    public enum Laws {}
}

extension Lazy.Laws where Value: ~Copyable {

    @inlinable
    public static func deferral(_ build: @escaping () throws(FactoryFailure) -> Value) -> Bool {
        var calls = 0
        let counted = { () throws(FactoryFailure) -> Value in
            calls += 1
            return try build()
        }
        let closure = Lazy<Value, FactoryFailure>(counted)
        let autoclosure = Lazy<Value, FactoryFailure>(try counted())
        _ = (closure, autoclosure)
        return calls == 0
    }

    @inlinable
    public static func repetition(
        _ build: @escaping () throws(FactoryFailure) -> Value
    ) -> Bool {
        var calls = 0
        let lazy = Lazy<Value, FactoryFailure> { () throws(FactoryFailure) -> Value in
            calls += 1
            return try build()
        }
        for access in 0..<3 {
            do {
                _ = try lazy()
            } catch {}
            guard calls == access + 1 else { return false }
        }
        return true
    }

    @inlinable
    public static func recovery(
        _ failure: FactoryFailure,
        then build: @escaping () throws(FactoryFailure) -> Value
    ) -> Bool {
        var failed = false
        let lazy = Lazy<Value, FactoryFailure> { () throws(FactoryFailure) -> Value in
            guard failed else {
                failed = true
                throw failure
            }
            return try build()
        }
        do {
            _ = try lazy()
            return false
        } catch {}
        do {
            _ = try lazy()
            return true
        } catch {
            return false
        }
    }

    @inlinable
    public static func sharing<State: Equatable>(
        _ initial: State,
        _ step: @escaping (inout State) throws(FactoryFailure) -> Value
    ) -> Bool {
        var captured = initial
        var expected = initial
        let lazy = Lazy<Value, FactoryFailure> { () throws(FactoryFailure) -> Value in
            try step(&captured)
        }
        for _ in 0..<3 {
            do {
                _ = try lazy()
            } catch {}
            do {
                _ = try step(&expected)
            } catch {}
            guard captured == expected else { return false }
        }
        return true
    }
}

extension Lazy.Laws where Value: ~Copyable, FactoryFailure == Never {

    @inlinable
    public static func repetition(values build: @escaping () -> Value) -> Bool {
        var calls = 0
        let lazy = Lazy<Value, Never> { () -> Value in
            calls += 1
            return build()
        }
        for access in 0..<3 {
            _ = lazy.value
            guard calls == access + 1 else { return false }
        }
        return true
    }
}
