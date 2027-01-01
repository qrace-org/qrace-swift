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

/// A sum of Pauli strings, each times a number: what is asked of a state or of counts.
public struct SparsePauliOp: @unchecked Sendable {
    // Several tasks may use it at once, as the library never changes it.
    let handle: QraceLayer.SparsePauliOp

    /// Makes the sum of Pauli strings, each with the number it is multiplied by:
    /// `SparsePauliOp([("ZZ", 1), ("XX", 0.5)])`. A string has a letter a qubit, `I`, `X`, `Y` or `Z`, and qubit 0 is
    /// the last.
    public init(_ list: [(String, Double)]) throws {
        handle = try QraceLayer.sparsePauliOpFromList(labels: list.map(\.0), coefficients: list.map(\.1))
    }

    /// How many qubits the observable is on.
    public var numQubits: Int {
        readInfallibly { try QraceLayer.sparsePauliOpNumQubits(observable: handle) }
    }

    /// Lists the Pauli strings with their numbers, as ``init(_:)`` takes them.
    public func toList() -> [(String, Double)] {
        readInfallibly {
            try (0..<QraceLayer.sparsePauliOpGetTermCount(observable: handle)).map {
                let term = try QraceLayer.sparsePauliOpGetTerm(observable: handle, index: $0)
                return (term.label!, term.coefficient)
            }
        }
    }
}
