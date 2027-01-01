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

import CQrace

/// A complex number, which Swift has none of its own of.
public struct Complex: Hashable, Sendable {
    public var real: Double
    public var imaginary: Double

    public init(_ real: Double, _ imaginary: Double = 0) {
        self.real = real
        self.imaginary = imaginary
    }
}

/// The state of some qubits, which ``getStatevector(_:)`` gives. It takes 16 bytes for each value they can have, which
/// its copies share and are given back when nothing uses it any more.
public struct Statevector: @unchecked Sendable {
    /// The most qubits a state may have to be given as a key for each value: about a million.
    private static let maxListedQubits = 20

    // Several tasks may use it at once, as the library never changes it.
    private let handle: QraceLayer.Statevector

    init(_ handle: QraceLayer.Statevector) {
        self.handle = handle
    }

    /// Makes a state with a letter a qubit, qubit 0 last: `0`, `1`, `+` for `h` of a 0, `-` for `h` of a 1, and `r` and
    /// `l` for those with an `s` after the `h`.
    public init(label: String) throws {
        handle = try QraceLayer.statevectorFromLabel(label: label)
    }

    /// How many qubits the state is of.
    public var numQubits: Int {
        readInfallibly { try QraceLayer.statevectorNumQubits(statevector: handle) }
    }

    /// Gives the amplitude of each value of the qubits, at the index the value is as a number: bit q of the index is
    /// qubit q.
    public func amplitudes() -> [Complex] {
        // The generated layer would copy a state that may fill half the memory once more.
        withExtendedLifetime(handle) {
            readInfallibly {
                var values: UnsafePointer<QraceComplex>?
                var count = 0
                try QraceLayer.check(qrace_statevector_get_amplitudes(handle.pointer, &values, &count))
                return UnsafeBufferPointer(start: values, count: count).map { Complex($0.re, $0.im) }
            }
        }
    }

    /// Gives one amplitude: the one at `index` of ``amplitudes()``.
    public func amplitude(_ index: Int) throws -> Complex {
        let index = try Checks.checkCount(index, "index")
        let value = try QraceLayer.statevectorGetAmplitude(statevector: handle, index: index)
        return Complex(value.re, value.im)
    }

    /// Gives how likely each value of the qubits is to be measured, at the index its amplitude has.
    public func probabilities() -> [Double] {
        readInfallibly { try QraceLayer.statevectorGetProbabilities(statevector: handle) }
    }

    /// Gives how likely each value of the qubits is to be measured, by the value as a key of counts writes it: qubit 0
    /// last. A value that is never measured is left out. For a state of 20 qubits at most.
    public func probabilitiesDict() throws -> [String: Double] {
        let numQubits = numQubits
        guard numQubits <= Statevector.maxListedQubits else {
            throw QraceError(
                .unsupported,
                "unsupported: probabilitiesDict() is for \(Statevector.maxListedQubits) qubits at most, "
                    + "and the state has \(numQubits): use probabilities()"
            )
        }
        var likely: [String: Double] = [:]
        for (index, probability) in probabilities().enumerated() where probability > 0 {
            let digits = String(index, radix: 2)
            let zeros = String(repeating: "0", count: max(0, numQubits - digits.count))
            likely[zeros + digits] = probability
        }
        return likely
    }

    /// Gives what the state is expected to measure of an observable: its mean over many shots.
    public func expectationValue(_ observable: SparsePauliOp) throws -> Double {
        try QraceLayer.statevectorExpectationValue(statevector: handle, observable: observable.handle)
    }

    /// Gives the state that a circuit leaves of this one, which stays as it is. The circuit is on as many qubits, and
    /// neither measures nor resets one.
    public func evolve(_ circuit: QuantumCircuit) async throws -> Statevector {
        try await Background.run {
            Statevector(try QraceLayer.statevectorEvolve(statevector: handle, circuit: circuit.handle))
        }
    }

    /// Measures every qubit of `shots` copies of the state, and counts what they were. The same `seed` gives the same
    /// counts.
    public func sampleCounts(shots: Int, seed: UInt64? = nil) async throws -> Counts {
        let shots = UInt64(try Checks.checkCount(shots, "shots"))
        return try await Background.run {
            try readCounts(try QraceLayer.statevectorSampleCounts(statevector: handle, shots: shots, seed: seed))
        }
    }

    /// Measures some qubits, or every one if none is named. Gives what they were and the state after that, and leaves
    /// this one as it is. The value is written as a key of counts is: the first of `qubits` last.
    public func measure(
        _ qubits: some Sequence<Int> = [],
        seed: UInt64? = nil
    ) async throws -> (value: String, state: Statevector) {
        let qubits = try Checks.checkCounts(qubits, "a qubit to measure")
        return try await Background.run {
            let measured = try QraceLayer.statevectorMeasure(statevector: handle, qubits: qubits, seed: seed)
            let state = try QraceLayer.measuredStateGetStatevector(measured: measured)
            return (value: try QraceLayer.measuredStateGetValue(measured: measured)!, state: Statevector(state))
        }
    }
}
