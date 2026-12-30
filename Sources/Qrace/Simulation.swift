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

/// How a qubit loses its state as time passes, in seconds.
public struct Relaxation: Hashable, Sendable {
    /// How long a qubit at 1 takes to fall to 0. It is above 0.
    public var t1: Double
    /// How long the phase between 0 and 1 takes to fade: above 0, and at most twice `t1`.
    public var t2: Double
    /// How long a gate lasts.
    public var gateSeconds: Double

    public init(t1: Double, t2: Double, gateSeconds: Double) {
        self.t1 = t1
        self.t2 = t2
        self.gateSeconds = gateSeconds
    }
}

/// What goes wrong with the qubits, and how often. A chance is from 0 to 1.
public struct NoiseModel: Hashable, Sendable {
    /// The chance that a gate flips a qubit it is on: an X after it.
    public var bitFlip: Double
    /// The chance that a gate flips the phase of a qubit it is on: a Z after it.
    public var phaseFlip: Double
    /// The chance that a gate on one qubit is followed by an X, a Y or a Z, each as likely.
    public var depolarizing: Double
    /// The same chance for a gate on two qubits or more, for each of its qubits.
    public var depolarizingTwoQubit: Double
    /// The chance that a gate on two qubits is followed by an error on the pair, each of the 15 as likely.
    public var depolarizingPair: Double
    /// The chance that a qubit at 0 is read as 1.
    public var readout0As1: Double
    /// The chance that a qubit at 1 is read as 0.
    public var readout1As0: Double
    /// How a qubit loses its state as time passes: it does not if left out.
    public var relaxation: Relaxation?
    /// The gates and qubits with noise of their own. Of several that fit, the last counts.
    public var local: [LocalNoise]

    public init(
        bitFlip: Double = 0,
        phaseFlip: Double = 0,
        depolarizing: Double = 0,
        depolarizingTwoQubit: Double = 0,
        depolarizingPair: Double = 0,
        readout0As1: Double = 0,
        readout1As0: Double = 0,
        relaxation: Relaxation? = nil,
        local: [LocalNoise] = []
    ) {
        self.bitFlip = bitFlip
        self.phaseFlip = phaseFlip
        self.depolarizing = depolarizing
        self.depolarizingTwoQubit = depolarizingTwoQubit
        self.depolarizingPair = depolarizingPair
        self.readout0As1 = readout0As1
        self.readout1As0 = readout1As0
        self.relaxation = relaxation
        self.local = local
    }

    /// Copies the model into the library.
    func makeHandle() throws -> QraceLayer.NoiseModel {
        let handle = try QraceLayer.noiseModelNew()
        try QraceLayer.noiseModelSetBitFlip(noise: handle, chance: bitFlip)
        try QraceLayer.noiseModelSetPhaseFlip(noise: handle, chance: phaseFlip)
        try QraceLayer.noiseModelSetDepolarizing(noise: handle, chance: depolarizing)
        try QraceLayer.noiseModelSetDepolarizingTwoQubit(noise: handle, chance: depolarizingTwoQubit)
        try QraceLayer.noiseModelSetDepolarizingPair(noise: handle, chance: depolarizingPair)
        try QraceLayer.noiseModelSetReadout0As1(noise: handle, chance: readout0As1)
        try QraceLayer.noiseModelSetReadout1As0(noise: handle, chance: readout1As0)
        if let relaxation {
            try QraceLayer.noiseModelSetRelaxation(
                noise: handle, t1: relaxation.t1, t2: relaxation.t2, gateSeconds: relaxation.gateSeconds)
        }
        for part in local {
            let qubits = try Checks.checkCounts(part.qubits, "a qubit with noise")
            try QraceLayer.noiseModelAddLocal(
                noise: handle, gate: part.gate, qubits: qubits, local: try part.noise.makeHandle())
        }
        return handle
    }
}

/// The noise of some gates or qubits, in place of that of the model it is in.
public struct LocalNoise: Hashable, Sendable {
    /// What goes wrong with them. It has no `local` of its own.
    public var noise: NoiseModel
    /// The name of the gates it is for, such as `cx`: every gate if left out, and qubits that wait or are read.
    public var gate: String?
    /// None for every qubit, one for that qubit, and several for the gates on exactly those.
    public var qubits: [Int]

    public init(_ noise: NoiseModel, gate: String? = nil, qubits: [Int] = []) {
        self.noise = noise
        self.gate = gate
        self.qubits = qubits
    }
}

/// How a circuit is simulated.
public struct SimulationOptions: Hashable, Sendable {
    /// How many times the circuit is run.
    public var shots: Int
    /// What the random numbers start from: the same seed gives the same counts. Each run has one of its own if left
    /// out.
    public var seed: UInt64?
    /// The most qubits a circuit may use, unless its gates are Clifford gates alone: 28 if left out, whose state takes
    /// 4 GiB.
    public var maxQubits: Int?
    /// How noisy the qubits are. Without it, gates and measurements are exact.
    public var noise: NoiseModel?

    public init(shots: Int = 1024, seed: UInt64? = nil, maxQubits: Int? = nil, noise: NoiseModel? = nil) {
        self.shots = shots
        self.seed = seed
        self.maxQubits = maxQubits
        self.noise = noise
    }

    /// Copies the options into the library.
    func makeHandle() throws -> QraceLayer.SimulationOptions {
        let handle = try QraceLayer.simulationOptionsNew()
        let shots = UInt64(try Checks.checkCount(shots, "shots"))
        try QraceLayer.simulationOptionsSetShots(options: handle, shots: shots)
        if let seed {
            try QraceLayer.simulationOptionsSetSeed(options: handle, seed: seed)
        }
        if let maxQubits {
            let maxQubits = try Checks.checkCount(maxQubits, "maxQubits")
            try QraceLayer.simulationOptionsSetMaxQubits(options: handle, maxQubits: maxQubits)
        }
        if let noise {
            try QraceLayer.simulationOptionsSetNoise(options: handle, noise: try noise.makeHandle())
        }
        return handle
    }
}

/// What a simulation measured.
public struct SimulationResult: Hashable, Sendable {
    private let counts: Counts
    /// How many times the circuit was run.
    public let shots: Int
    /// What the random numbers started from: given again, it gives the same counts again.
    public let seed: UInt64

    init(_ handle: QraceLayer.SimulationResult) throws {
        counts = try readCounts(try QraceLayer.simulationResultGetCounts(result: handle))
        shots = Int(try QraceLayer.simulationResultGetShots(result: handle))
        seed = try QraceLayer.simulationResultGetSeed(result: handle)
    }

    /// Gives how many shots measured each value of the bits.
    public func getCounts() -> Counts {
        counts
    }
}

/// Runs a circuit shot by shot, with the noise of the options if they have any, and counts what its bits measured. It
/// holds up no other task, and cannot be stopped once it runs.
public func simulate(
    _ circuit: QuantumCircuit,
    options: SimulationOptions = SimulationOptions()
) async throws -> SimulationResult {
    try await Background.run {
        let options = try options.makeHandle()
        return try SimulationResult(try QraceLayer.simulate(circuit: circuit.handle, options: options))
    }
}

/// Gives the state a circuit leaves that neither measures nor resets a qubit it has used. The circuit has 28 qubits at
/// most.
public func getStatevector(_ circuit: QuantumCircuit) async throws -> Statevector {
    try await Background.run { Statevector(try QraceLayer.getStatevector(circuit: circuit.handle)) }
}

/// Gives what an observable is expected to measure of the state a circuit leaves: its mean over many shots. A circuit
/// of Clifford gates alone may have up to 10,000 qubits, and any other 28.
public func getExpectationValue(_ circuit: QuantumCircuit, _ observable: SparsePauliOp) async throws -> Double {
    try await Background.run {
        try QraceLayer.getExpectationValue(circuit: circuit.handle, observable: observable.handle)
    }
}

/// Gives what an observable is expected to measure on the noisy qubits of the options: the mean of what the state of
/// each shot is expected to, which is as close as the shots are many. The circuit may measure and reset as it goes, and
/// what it leaves is then the state after that.
public func estimateExpectationValue(
    _ circuit: QuantumCircuit,
    _ observable: SparsePauliOp,
    options: SimulationOptions = SimulationOptions()
) async throws -> Double {
    try await Background.run {
        try QraceLayer.estimateExpectationValue(
            circuit: circuit.handle,
            observable: observable.handle,
            options: try options.makeHandle()
        )
    }
}

/// Gives how fast the expected value of an observable grows with each parameter of a circuit: a number a parameter, in
/// the order of its ``QuantumCircuit/parameters``. Every parameter is given a value.
public func getGradient(
    _ circuit: QuantumCircuit,
    _ values: [String: Double],
    _ observable: SparsePauliOp
) async throws -> [Double] {
    try await Background.run {
        let gradient = try QraceLayer.getGradient(
            circuit: circuit.handle,
            names: Array(values.keys),
            values: Array(values.values),
            observable: observable.handle
        )
        return try QraceLayer.gradientGetValues(gradient: gradient)
    }
}
