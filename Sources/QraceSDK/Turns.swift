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

/// Turns that a number of tasks may have at once. The others wait, and have theirs in the order they came.
actor Turns {
    /// A task that waits for its turn, and the number it is known by.
    private struct Waiter {
        let number: Int
        let continuation: CheckedContinuation<Void, any Error>
    }

    private(set) var freeCount: Int
    private var waiters: [Waiter] = []
    private var nextNumber = 0

    /// How many tasks wait for a turn.
    var waitingCount: Int { waiters.count }

    init(count: Int) {
        freeCount = count
    }

    /// Takes a turn, or waits for one. If the task is cancelled while it waits, it has no turn, and this throws a
    /// `CancellationError` at once.
    func take() async throws {
        if freeCount > 0 {
            freeCount -= 1
            return
        }
        let number = nextNumber
        nextNumber += 1
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                waiters.append(Waiter(number: number, continuation: continuation))
            }
        } onCancel: {
            // It has to wait for the actor, so the waiter is in the queue by then, or has its turn already.
            Task { await leave(number) }
        }
    }

    /// Gives a turn to the task that has waited longest, if there is one.
    func giveBack() {
        if waiters.isEmpty {
            freeCount += 1
        } else {
            waiters.removeFirst().continuation.resume()
        }
    }

    /// Takes a waiter out of the queue, unless it was given its turn before.
    private func leave(_ number: Int) {
        if let place = waiters.firstIndex(where: { $0.number == number }) {
            waiters.remove(at: place).continuation.resume(throwing: CancellationError())
        }
    }
}
