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

/// Which qubits a layer of an ansatz ties together.
public enum Entanglement: Int, Sendable {
    /// Each qubit with the next, the last pair first. It does what `full` does, with fewer gates.
    case reverseLinear = 0
    /// Each qubit with the next, the first pair first.
    case linear = 1
    /// The last qubit with the first, and then as `linear`.
    case circular = 2
    /// Each qubit with every one after it.
    case full = 3

    var layerEntanglement: QraceLayer.Entanglement {
        QraceLayer.Entanglement(rawValue: rawValue)!
    }
}

/// Makes the quantum Fourier transform. Its `inverse()` undoes it.
public func qft(_ numQubits: Int) throws -> QuantumCircuit {
    QuantumCircuit(try QraceLayer.qft(numQubits: try Checks.checkCount(numQubits, "numQubits")))
}

/// Makes the circuit that finds how far `unitary` turns the phase of a state. The first `numEvaluationQubits` qubits
/// are measured afterwards: the number they make, of 2 to the power of how many they are, is the part of a whole turn.
/// The qubits of the unitary follow them.
public func phaseEstimation(_ numEvaluationQubits: Int, _ unitary: QuantumCircuit) throws -> QuantumCircuit {
    let numEvaluationQubits = try Checks.checkCount(numEvaluationQubits, "numEvaluationQubits")
    return QuantumCircuit(
        try QraceLayer.phaseEstimation(numEvaluationQubits: numEvaluationQubits, unitary: unitary.handle))
}

/// Makes what marks the values a search looks for, each written as a key of counts is, qubit 0 last:
/// `groverOracle(["011"])`.
public func groverOracle(_ markedStates: [String]) throws -> QuantumCircuit {
    QuantumCircuit(try QraceLayer.groverOracle(markedStates: markedStates))
}

/// Makes one step of Grover's search. The search starts from what `statePreparation` makes of qubits at 0, or from
/// every value alike if it is left out.
public func groverOperator(
    _ oracle: QuantumCircuit,
    statePreparation: QuantumCircuit? = nil
) throws -> QuantumCircuit {
    QuantumCircuit(
        try QraceLayer.groverOperator(oracle: oracle.handle, statePreparation: statePreparation?.handle))
}

/// Works out how many steps of a search make a marked value most likely, where `numSolutions` of the values of
/// `numQubits` qubits are marked and the search starts from every value alike.
public func optimalNumIterations(numSolutions: Int, numQubits: Int) throws -> Int {
    let numSolutions = UInt64(try Checks.checkCount(numSolutions, "numSolutions"))
    let numQubits = try Checks.checkCount(numQubits, "numQubits")
    return Int(try QraceLayer.optimalNumIterations(numSolutions: numSolutions, numQubits: numQubits))
}

/// Makes an ansatz for VQE, of real amplitudes: `ry` on each qubit, `reps` times followed by a layer of `cx` and `ry`
/// again. Its parameters are `theta_0` and on.
public func realAmplitudes(
    _ numQubits: Int,
    entanglement: Entanglement = .reverseLinear,
    reps: Int = 3
) throws -> QuantumCircuit {
    QuantumCircuit(
        try QraceLayer.realAmplitudes(
            numQubits: try Checks.checkCount(numQubits, "numQubits"),
            entanglement: entanglement.layerEntanglement,
            reps: try Checks.checkCount(reps, "reps")
        )
    )
}

/// Makes an ansatz as ``realAmplitudes(_:entanglement:reps:)`` does, with an `rz` on each qubit after each layer of
/// `ry`.
public func efficientSU2(
    _ numQubits: Int,
    entanglement: Entanglement = .reverseLinear,
    reps: Int = 3
) throws -> QuantumCircuit {
    QuantumCircuit(
        try QraceLayer.efficientSu2(
            numQubits: try Checks.checkCount(numQubits, "numQubits"),
            entanglement: entanglement.layerEntanglement,
            reps: try Checks.checkCount(reps, "reps")
        )
    )
}

/// Makes the ansatz of QAOA for a cost to make the least. Its parameters are `beta_0` and on, and then `gamma_0` and
/// on, `reps` of each.
public func qaoaAnsatz(_ costOperator: SparsePauliOp, reps: Int = 1) throws -> QuantumCircuit {
    let reps = try Checks.checkCount(reps, "reps")
    return QuantumCircuit(try QraceLayer.qaoaAnsatz(costOperator: costOperator.handle, reps: reps))
}

/// Makes the sum of two numbers: `b` becomes `a + b`. The registers are `a` and `b`, of `numStateQubits` each, `carry`
/// and `helper`, of one each.
public func adder(_ numStateQubits: Int) throws -> QuantumCircuit {
    QuantumCircuit(
        try QraceLayer.adder(numStateQubits: try Checks.checkCount(numStateQubits, "numStateQubits")))
}

/// Makes the product of two numbers: `product` becomes `a * b`. The registers are `a` and `b`, of `numStateQubits`
/// each, `product`, twice as long, and `helper`, of one.
public func multiplier(_ numStateQubits: Int) throws -> QuantumCircuit {
    QuantumCircuit(
        try QraceLayer.multiplier(numStateQubits: try Checks.checkCount(numStateQubits, "numStateQubits")))
}

/// Makes a given state of qubits at 0: `prepareState([Complex(0.6), Complex(0, 0.8)])`. It has an amplitude for each
/// value of the qubits, as ``Statevector/amplitudes()`` gives them.
public func prepareState(_ amplitudes: [Complex]) throws -> QuantumCircuit {
    let amplitudes = amplitudes.map { QraceLayer.Complex(re: $0.real, im: $0.imaginary) }
    return QuantumCircuit(try QraceLayer.prepareState(amplitudes: amplitudes))
}
