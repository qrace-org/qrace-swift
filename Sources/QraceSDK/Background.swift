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

/// Runs what may take long apart from the threads that tasks share, of which there is one a core: a few simulations
/// would hold up every other task.
enum Background {
    /// As many may run at once as there are cores: more would be no faster, and each takes threads and memory.
    static let sharedTurns = Turns(count: ProcessInfo.processInfo.activeProcessorCount)

    /// Runs `work` on a thread of its own once it has a turn, and waits for it without holding a thread. A task that
    /// is cancelled before that does not start it.
    static func run<Value: Sendable>(
        taking turns: Turns = sharedTurns, _ work: @escaping @Sendable () throws -> Value
    ) async throws -> Value {
        try Task.checkCancellation()
        try await turns.take()
        // It may have been cancelled as it was given its turn, which it has to give back all the same.
        let result = Task.isCancelled ? .failure(CancellationError()) : await runOnThread(work)
        await turns.giveBack()
        return try result.get()
    }

    private static func runOnThread<Value: Sendable>(
        _ work: @escaping @Sendable () throws -> Value
    ) async -> Result<Value, any Error> {
        await withCheckedContinuation { continuation in
            // On Linux the global queue has the threads of the tasks. A queue of one's own has others.
            DispatchQueue(label: "qrace").async {
                continuation.resume(returning: Result(catching: work))
            }
        }
    }
}
