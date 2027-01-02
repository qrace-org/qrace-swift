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

/// Finds the fits of a qubit or coupler in what a node measured. What it throws is why it finds none: the qubit or
/// coupler is not calibrated, and the tune goes on.
public typealias Analyse = @Sendable (_ dataset: Dataset, _ element: String) async throws -> Fits

/// A node of the caller's own, for the `nodes` of a session.
public struct Node: @unchecked Sendable {
    // Several tasks may use it at once, as the library only reads it.
    let handle: QraceTunerLayer.Node
    /// What the node is called.
    public let name: String
    private let analyse: Analyse?

    /// Reads a node from the texts themselves, and not the names of files. One that is wrong is a ``TunerError`` that says
    /// in which line.
    ///
    /// - Parameters:
    ///   - text: What the node is, as TOML.
    ///   - program: What it plays, as OpenQASM 3.
    ///   - analyse: For a node whose text says `caller = true`: finds the fits in what it measures.
    public init(text: String, program: String, analyse: Analyse? = nil) throws {
        handle = try QraceTunerLayer.nodeRead(text: text, program: program)
        name = try QraceTunerLayer.nodeGetName(node: handle)!
        self.analyse = analyse
    }

    /// Gives a tune what the function finds of each element in what the node measured.
    func giveFits(_ tune: Closable<QraceTunerLayer.Tune>, _ dataset: Dataset, _ elements: [String]) async throws {
        guard let analyse else {
            return
        }
        for element in elements {
            do {
                try setFits(tune.get(), element, await analyse(dataset, element))
            } catch {
                let reason = "\(error)".split(separator: "\0").joined(separator: " ")
                try QraceTunerLayer.tuneSetFailure(tune: tune.get(), element: element, reason: reason)
            }
        }
    }
}

private func setFits(_ tune: QraceTunerLayer.Tune, _ element: String, _ fits: Fits) throws {
    let found = Array(fits)
    try QraceTunerLayer.tuneSetFits(
        tune: tune,
        element: element,
        names: found.map(\.key),
        values: found.map(\.value.value),
        errors: found.map { $0.value.error ?? .nan }
    )
}
