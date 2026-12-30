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

/// A device, as a circuit is fitted to it: its qubits, its gates and which qubits are coupled.
public struct Target: @unchecked Sendable {
    // Several tasks may use it at once, as the library never changes it.
    let handle: QraceLayer.Target

    /// Makes a device of qubits counted from 0. `couplingMap` is the pairs of qubits a gate can be on, either way
    /// round, and `basisGates` are named as in `stdgates.inc`: `["rx", "ry", "rz", "cz"]`.
    public init(numQubits: Int, couplingMap: [(Int, Int)], basisGates: [String]) throws {
        let couplings = try couplingMap.map { qubit1, qubit2 in
            QraceLayer.Coupling(
                qubit1: try Checks.checkCount(qubit1, "a qubit of couplingMap"),
                qubit2: try Checks.checkCount(qubit2, "a qubit of couplingMap")
            )
        }
        handle = try QraceLayer.targetNew(
            numQubits: try Checks.checkCount(numQubits, "numQubits"), couplings: couplings, basisGates: basisGates)
    }

    /// Makes the device a device configuration of qrace-control describes, from the text of its JSON or YAML file. Qubits
    /// and couplings that are not calibrated are left out.
    public init(deviceConfig: String) throws {
        handle = try QraceLayer.targetFromDeviceConfig(text: deviceConfig)
    }

    init(_ handle: QraceLayer.Target) {
        self.handle = handle
    }

    /// The numbers of its qubits. One may be missing, as that of a qubit out of use.
    public var qubits: [Int] {
        readInfallibly { try QraceLayer.targetGetQubits(target: handle) }
    }

    /// The pairs of qubits a gate can be on, either way round.
    public var couplingMap: [(Int, Int)] {
        readInfallibly {
            try (0..<QraceLayer.targetGetCouplingCount(target: handle)).map {
                let coupling = try QraceLayer.targetGetCoupling(target: handle, index: $0)
                return (coupling.qubit1, coupling.qubit2)
            }
        }
    }
}

/// How a circuit is fitted to a target.
public struct TranspileOptions: Hashable, Sendable {
    /// How much is done to make the circuit short, from 0 to 3.
    public var optimizationLevel: Int
    /// The qubit of the target each qubit of the circuit starts on: chosen if left out.
    public var initialLayout: [Int]?
    /// Whether the circuit starts by resetting the qubits it uses, which a device starts a shot with as the last one
    /// left them.
    public var shouldResetQubits: Bool

    public init(optimizationLevel: Int = 2, initialLayout: [Int]? = nil, shouldResetQubits: Bool = true) {
        self.optimizationLevel = optimizationLevel
        self.initialLayout = initialLayout
        self.shouldResetQubits = shouldResetQubits
    }

    /// Copies the options into the library.
    func makeHandle() throws -> QraceLayer.TranspileOptions {
        guard let level = UInt8(exactly: optimizationLevel), level <= 3 else {
            throw QraceError(.invalidInput, "optimizationLevel is \(optimizationLevel), and must be 0 to 3")
        }
        let handle = try QraceLayer.transpileOptionsNew()
        try QraceLayer.transpileOptionsSetOptimizationLevel(options: handle, level: level)
        if let initialLayout {
            let qubits = try Checks.checkCounts(initialLayout, "a qubit of initialLayout")
            try QraceLayer.transpileOptionsSetInitialLayout(options: handle, qubits: qubits)
        }
        try QraceLayer.transpileOptionsSetShouldResetQubits(options: handle, shouldResetQubits: shouldResetQubits)
        return handle
    }
}

/// A circuit fitted to a target, and where its qubits are.
public struct FittedCircuit: Sendable {
    /// The circuit on the qubits of the target, which it names as hardware qubits: `$3`.
    public let circuit: QuantumCircuit
    /// The qubit of the target that each qubit of the circuit starts on.
    public let initialLayout: [Int]
    /// The one it is on at the end, which differs where qubits were swapped to meet.
    public let finalLayout: [Int]

    init(_ handle: QraceLayer.FittedCircuit) throws {
        circuit = QuantumCircuit(try QraceLayer.fittedCircuitGetCircuit(fitted: handle))
        initialLayout = try QraceLayer.fittedCircuitGetInitialLayout(fitted: handle)
        finalLayout = try QraceLayer.fittedCircuitGetFinalLayout(fitted: handle)
    }
}

/// Fits a circuit to a device: gives one that does the same with the gates of the target only, on qubits it couples. It
/// holds up no other task, and cannot be stopped once it runs.
public func transpile(
    _ circuit: QuantumCircuit,
    target: Target,
    options: TranspileOptions = TranspileOptions()
) async throws -> FittedCircuit {
    try await Background.run {
        let options = try options.makeHandle()
        return try FittedCircuit(
            try QraceLayer.transpile(circuit: circuit.handle, target: target.handle, options: options))
    }
}
