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

import Dispatch
import Foundation

/// Makes a call that may wait for an instrument on a thread that may block, as those that run tasks may not.
func runBlocking<Value: Sendable>(_ call: @escaping @Sendable () throws -> Value) async throws -> Value {
    try await withCheckedThrowingContinuation { continuation in
        DispatchQueue.global().async {
            continuation.resume(with: Result(catching: call))
        }
    }
}

/// Something the library keeps for its caller, which any task may use or close. It is freed once it is closed and
/// the calls that use it are done.
final class Closable<Handle>: @unchecked Sendable {
    private let lock = NSLock()
    private var handle: Handle?
    private let name: String

    init(_ handle: Handle, name: String) {
        self.handle = handle
        self.name = name
    }

    func get() throws -> Handle {
        guard let handle = lock.withLock({ handle }) else {
            throw TunerError(.connection, "the \(name) is closed")
        }
        return handle
    }

    func close() {
        lock.withLock { handle = nil }
    }
}
