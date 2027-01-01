// This code is part of qrace.
//
// (C) Copyright Chalmers Next Labs AB 2026
//
// This code is licensed under the Apache License, Version 2.0. You may
// obtain a copy of this license in the LICENSE file in the root directory
// of this source tree or at http://www.apache.org/licenses/LICENSE-2.0.
//
// Any modifications or derivative works of this code must retain this
// copyright notice, and modified files need to carry a notice indicating
// that they have been altered from the originals.

/// Checks of numbers before they reach the library, which has none below 0 for a size or a place.
enum Checks {
    /// How many there are, or which one: a number from 0. `name` is what the message calls it.
    static func checkCount(_ count: Int, _ name: String) throws -> Int {
        guard count >= 0 else {
            throw QraceError(.invalidInput, "\(name) is \(count), and must be 0 or more")
        }
        return count
    }

    /// Checks each number of a list as ``checkCount(_:_:)`` does.
    static func checkCounts(_ counts: some Sequence<Int>, _ name: String) throws -> [Int] {
        try counts.map { try checkCount($0, name) }
    }

    /// A number that the library has 32 bits for.
    static func checkInt32(_ number: Int, _ name: String) throws -> Int32 {
        guard let checked = Int32(exactly: number) else {
            throw QraceError(.invalidInput, "\(name) is \(number), which does not fit in 32 bits")
        }
        return checked
    }
}

/// Reads what the library can always give, of a value that is made: a failure is a fault of the library's own, and
/// ends the program as any broken promise does.
func readInfallibly<Value>(_ read: () throws -> Value) -> Value {
    do {
        return try read()
    } catch {
        fatalError("qrace failed at what cannot fail: \(error)")
    }
}
