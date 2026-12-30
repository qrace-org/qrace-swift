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


/// Checks of numbers before they reach the library, which has no negative counts.
enum Checks {
    /// How many there are, or which one: a number from 0.
    static func checkCount(_ count: Int, _ name: String) throws -> UInt32 {
        guard let checked = UInt32(exactly: count) else {
            throw ControlError(.invalidInput, "\(name) is \(count), and must be 0 or more, up to \(UInt32.max)")
        }
        return checked
    }

    /// A time to wait, in milliseconds.
    static func checkTimeout(_ timeout: Duration) throws -> UInt32 {
        let milliseconds = (timeout / .milliseconds(1)).rounded(.up)
        guard milliseconds > 0, let checked = UInt32(exactly: milliseconds) else {
            throw ControlError(.invalidInput, "a timeout is above 0, and 49 days at most, not \(timeout)")
        }
        return checked
    }
}
