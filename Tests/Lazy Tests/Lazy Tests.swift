import Lazy
import Lazy_Test_Support
import Testing

enum `Lazy Tests` {}

extension `Lazy Tests` {
    @Suite
    struct `Lazy evaluates its builder on each value access` {

        @Test
        func `value returns what the builder produces`() {
            let lazy = Lazy(42)

            #expect(lazy.value == 42)
        }

        @Test
        func `autoclosure form defers evaluation until access`() {
            final class Box {
                var invoked = false
            }
            let box = Box()

            func build() -> Int {
                box.invoked = true
                return 1
            }

            let lazy = Lazy(build())
            #expect(!box.invoked)

            _ = lazy.value
            #expect(box.invoked)
        }

        @Test
        func `builder is re-invoked on every access`() {
            final class Box {
                var count = 0
            }
            let box = Box()

            let lazy = Lazy { () -> Int in
                box.count += 1
                return box.count
            }

            #expect(lazy.value == 1)
            #expect(lazy.value == 2)
            #expect(box.count == 2)
        }
    }
}

private enum FactoryError: Swift.Error, Equatable { case unavailable }
private struct Token: ~Copyable { let value: Int }

extension `Lazy Tests`.`Lazy evaluates its builder on each value access` {
    @Test func `throwing factories retry and produce noncopyable values`() throws {
        var attempts = 0
        let lazy = Lazy { () throws(FactoryError) -> Token in
            attempts += 1
            if attempts == 1 { throw .unavailable }
            return Token(value: attempts)
        }
        #expect(attempts == 0)
        #expect(throws: FactoryError.unavailable) { _ = try lazy() }
        let second = try lazy()
        #expect(second.value == 2)
        let third = try lazy()
        #expect(third.value == 3)
    }

    @Test func `throwing autoclosures defer evaluation`() throws {
        var calls = 0
        func produce() throws(FactoryError) -> Int {
            calls += 1
            return calls
        }
        let lazy = Lazy<Int, FactoryError>(try produce())
        #expect(calls == 0)
        #expect(try lazy() == 1)
        #expect(try lazy() == 2)
    }

    @Test func `infallible factories infer Never and support both access styles`() {
        let lazy: Lazy<Int, Never> = Lazy(42)
        #expect(lazy.value == 42)
        #expect(lazy() == 42)
        let owned = Lazy { Token(value: 1) }
        let token = owned.value
        #expect(token.value == 1)
    }
}

extension `Lazy Tests` {
    @Suite
    struct `Lazy meets its laws` {

        fileprivate static func fail() throws(FactoryError) -> Int {
            throw .unavailable
        }

        @Test
        func `creating a Lazy never runs the builder`() {
            let value = Lazy<Int, Never>.Laws.deferral { 1 }
            #expect(value)
            let failure = Lazy<Int, FactoryError>.Laws.deferral(Self.fail)
            #expect(failure)
            let noncopyable = Lazy<Token, Never>.Laws.deferral { Token(value: 1) }
            #expect(noncopyable)
        }

        @Test
        func `every access runs the builder again`() {
            let call = Lazy<Int, Never>.Laws.repetition({ 1 })
            #expect(call)
            let value = Lazy<Int, Never>.Laws.repetition(values: { 1 })
            #expect(value)
            let noncopyable = Lazy<Token, Never>.Laws.repetition(values: { Token(value: 1) })
            #expect(noncopyable)
            let failure = Lazy<Int, FactoryError>.Laws.repetition(Self.fail)
            #expect(failure)
        }

        @Test
        func `a throwing access leaves nothing behind`() {
            let copyable = Lazy<Int, FactoryError>.Laws.recovery(.unavailable) { () throws(FactoryError) -> Int in 1 }
            #expect(copyable)
            let noncopyable = Lazy<Token, FactoryError>.Laws.recovery(.unavailable) { () throws(FactoryError) -> Token in Token(value: 1) }
            #expect(noncopyable)
        }

        @Test
        func `captured state is shared by all accesses`() {
            let infallible = Lazy<Int, Never>.Laws.sharing(0) { (count: inout Int) -> Int in
                count += 1
                return count
            }
            #expect(infallible)
            let throwing = Lazy<Token, FactoryError>.Laws.sharing(0) { (count: inout Int) throws(FactoryError) -> Token in
                count += 1
                if count.isMultiple(of: 2) { throw .unavailable }
                return Token(value: count)
            }
            #expect(throwing)
        }
    }
}
