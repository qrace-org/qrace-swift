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

/// Some qubits, or some bits, under one name.
public struct Register: Hashable, Sendable {
    /// What a program calls them.
    public let name: String
    /// How many there are.
    public let size: Int

    public init(name: String, size: Int) {
        self.name = name
        self.size = size
    }

    init(_ register: QraceLayer.Register) {
        self.init(name: register.name!, size: register.size)
    }
}

/// A quantum circuit, built with Qiskit's methods. It is an OpenQASM 3 program underneath.
///
/// A qubit is a number, from 0 in the order the qubits were added, and so is a bit. Angles are in radians. It is a
/// value, as an array is: a change to one is no change to a copy of it.
public struct QuantumCircuit: @unchecked Sendable {
    // Several tasks may use it at once, as the library only reads it: what changes is one that nobody else holds.
    private(set) var handle: QraceLayer.QuantumCircuit

    init(_ handle: QraceLayer.QuantumCircuit) {
        self.handle = handle
    }

    /// Makes a circuit of qubits in a register `q` and bits in a register `c`.
    public init(_ numQubits: Int = 0, _ numClbits: Int = 0) throws {
        self.init(
            try QraceLayer.quantumCircuitNew(
                numQubits: try Checks.checkCount(numQubits, "numQubits"),
                numClbits: try Checks.checkCount(numClbits, "numClbits")
            )
        )
    }

    /// Reads an OpenQASM 3 program, or an OpenQASM 2 one. All of it is kept.
    public init(qasm: String) throws {
        self.init(try QraceLayer.quantumCircuitFromQasm(qasm: qasm))
    }

    /// Reads the program in a file, with the files it includes, which are read from beside it.
    public init(contentsOfFile path: String) throws {
        self.init(try QraceLayer.quantumCircuitFromQasmFile(path: path))
    }

    /// How many qubits the circuit has.
    public var numQubits: Int {
        readInfallibly { try QraceLayer.quantumCircuitNumQubits(circuit: handle) }
    }

    /// How many bits the circuit has.
    public var numClbits: Int {
        readInfallibly { try QraceLayer.quantumCircuitNumClbits(circuit: handle) }
    }

    /// The registers of qubits, in the order of their qubits.
    public var qregs: [Register] {
        readInfallibly {
            try (0..<QraceLayer.quantumCircuitGetQregCount(circuit: handle)).map {
                Register(try QraceLayer.quantumCircuitGetQreg(circuit: handle, index: $0))
            }
        }
    }

    /// The registers of bits, in the order of their bits.
    public var cregs: [Register] {
        readInfallibly {
            try (0..<QraceLayer.quantumCircuitGetCregCount(circuit: handle)).map {
                Register(try QraceLayer.quantumCircuitGetCreg(circuit: handle, index: $0))
            }
        }
    }

    /// The names of the parameters that have no value yet: the inputs of the program.
    public var parameters: [String] {
        readInfallibly {
            try (0..<QraceLayer.quantumCircuitGetParameterCount(circuit: handle)).map {
                try QraceLayer.quantumCircuitGetParameter(circuit: handle, index: $0)!
            }
        }
    }

    /// Adds qubits under a name, numbered after the ones there are.
    public mutating func addQuantumRegister(size: Int, name: String) throws {
        let size = try Checks.checkCount(size, "size")
        try change { try QraceLayer.quantumCircuitAddQuantumRegister(circuit: $0, size: size, name: name) }
    }

    /// Adds bits under a name, numbered after the ones there are.
    public mutating func addClassicalRegister(size: Int, name: String) throws {
        let size = try Checks.checkCount(size, "size")
        try change { try QraceLayer.quantumCircuitAddClassicalRegister(circuit: $0, size: size, name: name) }
    }

    /// The Hadamard gate.
    public mutating func h(_ qubit: Int) throws {
        try append("h", qubits: [qubit])
    }

    /// The Pauli X gate: a bit flip.
    public mutating func x(_ qubit: Int) throws {
        try append("x", qubits: [qubit])
    }

    /// The Pauli Y gate.
    public mutating func y(_ qubit: Int) throws {
        try append("y", qubits: [qubit])
    }

    /// The Pauli Z gate: a phase flip.
    public mutating func z(_ qubit: Int) throws {
        try append("z", qubits: [qubit])
    }

    /// The square root of Z.
    public mutating func s(_ qubit: Int) throws {
        try append("s", qubits: [qubit])
    }

    /// The inverse of ``s(_:)``.
    public mutating func sdg(_ qubit: Int) throws {
        try append("sdg", qubits: [qubit])
    }

    /// The square root of ``s(_:)``.
    public mutating func t(_ qubit: Int) throws {
        try append("t", qubits: [qubit])
    }

    /// The inverse of ``t(_:)``.
    public mutating func tdg(_ qubit: Int) throws {
        try append("tdg", qubits: [qubit])
    }

    /// The square root of X.
    public mutating func sx(_ qubit: Int) throws {
        try append("sx", qubits: [qubit])
    }

    /// The gate that does nothing.
    public mutating func id(_ qubit: Int) throws {
        try append("id", qubits: [qubit])
    }

    /// A phase of `theta` on 1, and none on 0.
    public mutating func p(_ theta: Double, _ qubit: Int) throws {
        try append("p", angles: [theta], qubits: [qubit])
    }

    /// `p` with an expression for its angle, as ``append(_:expressions:qubits:)`` takes it.
    public mutating func p(_ theta: String, _ qubit: Int) throws {
        try append("p", expressions: [theta], qubits: [qubit])
    }

    /// A turn by `theta` about the x axis.
    public mutating func rx(_ theta: Double, _ qubit: Int) throws {
        try append("rx", angles: [theta], qubits: [qubit])
    }

    /// `rx` with an expression for its angle, as ``append(_:expressions:qubits:)`` takes it.
    public mutating func rx(_ theta: String, _ qubit: Int) throws {
        try append("rx", expressions: [theta], qubits: [qubit])
    }

    /// A turn by `theta` about the y axis.
    public mutating func ry(_ theta: Double, _ qubit: Int) throws {
        try append("ry", angles: [theta], qubits: [qubit])
    }

    /// `ry` with an expression for its angle, as ``append(_:expressions:qubits:)`` takes it.
    public mutating func ry(_ theta: String, _ qubit: Int) throws {
        try append("ry", expressions: [theta], qubits: [qubit])
    }

    /// A turn by `phi` about the z axis.
    public mutating func rz(_ phi: Double, _ qubit: Int) throws {
        try append("rz", angles: [phi], qubits: [qubit])
    }

    /// `rz` with an expression for its angle, as ``append(_:expressions:qubits:)`` takes it.
    public mutating func rz(_ phi: String, _ qubit: Int) throws {
        try append("rz", expressions: [phi], qubits: [qubit])
    }

    /// Any gate on one qubit, by its three angles: OpenQASM's `U`.
    public mutating func u(_ theta: Double, _ phi: Double, _ lam: Double, _ qubit: Int) throws {
        try append("U", angles: [theta, phi, lam], qubits: [qubit])
    }

    /// X on the target if the control is 1: the CNOT gate.
    public mutating func cx(_ control: Int, _ target: Int) throws {
        try append("cx", qubits: [control, target])
    }

    /// Y on the target if the control is 1.
    public mutating func cy(_ control: Int, _ target: Int) throws {
        try append("cy", qubits: [control, target])
    }

    /// Z on the target if the control is 1.
    public mutating func cz(_ control: Int, _ target: Int) throws {
        try append("cz", qubits: [control, target])
    }

    /// The Hadamard gate on the target if the control is 1.
    public mutating func ch(_ control: Int, _ target: Int) throws {
        try append("ch", qubits: [control, target])
    }

    /// ``p(_:_:)`` on the target if the control is 1.
    public mutating func cp(_ theta: Double, _ control: Int, _ target: Int) throws {
        try append("cp", angles: [theta], qubits: [control, target])
    }

    /// `cp` with an expression for its angle, as ``append(_:expressions:qubits:)`` takes it.
    public mutating func cp(_ theta: String, _ control: Int, _ target: Int) throws {
        try append("cp", expressions: [theta], qubits: [control, target])
    }

    /// ``rx(_:_:)`` on the target if the control is 1.
    public mutating func crx(_ theta: Double, _ control: Int, _ target: Int) throws {
        try append("crx", angles: [theta], qubits: [control, target])
    }

    /// `crx` with an expression for its angle, as ``append(_:expressions:qubits:)`` takes it.
    public mutating func crx(_ theta: String, _ control: Int, _ target: Int) throws {
        try append("crx", expressions: [theta], qubits: [control, target])
    }

    /// ``ry(_:_:)`` on the target if the control is 1.
    public mutating func cry(_ theta: Double, _ control: Int, _ target: Int) throws {
        try append("cry", angles: [theta], qubits: [control, target])
    }

    /// `cry` with an expression for its angle, as ``append(_:expressions:qubits:)`` takes it.
    public mutating func cry(_ theta: String, _ control: Int, _ target: Int) throws {
        try append("cry", expressions: [theta], qubits: [control, target])
    }

    /// ``rz(_:_:)`` on the target if the control is 1.
    public mutating func crz(_ theta: Double, _ control: Int, _ target: Int) throws {
        try append("crz", angles: [theta], qubits: [control, target])
    }

    /// `crz` with an expression for its angle, as ``append(_:expressions:qubits:)`` takes it.
    public mutating func crz(_ theta: String, _ control: Int, _ target: Int) throws {
        try append("crz", expressions: [theta], qubits: [control, target])
    }

    /// Qiskit's `u` on the target, with a phase of `gamma` more, if the control is 1.
    public mutating func cu(
        _ theta: Double,
        _ phi: Double,
        _ lam: Double,
        _ gamma: Double,
        _ control: Int,
        _ target: Int
    ) throws {
        try append("cu", angles: [theta, phi, lam, gamma], qubits: [control, target])
    }

    /// Two qubits change places.
    public mutating func swap(_ qubit1: Int, _ qubit2: Int) throws {
        try append("swap", qubits: [qubit1, qubit2])
    }

    /// X on the target if both controls are 1: the Toffoli gate.
    public mutating func ccx(_ control1: Int, _ control2: Int, _ target: Int) throws {
        try append("ccx", qubits: [control1, control2, target])
    }

    /// Two targets change places if the control is 1: the Fredkin gate.
    public mutating func cswap(_ control: Int, _ target1: Int, _ target2: Int) throws {
        try append("cswap", qubits: [control, target1, target2])
    }

    /// Applies a gate by its name: any above, another of `stdgates.inc`, or one the program defines.
    public mutating func append(_ name: String, angles: [Double] = [], qubits: some Sequence<Int>) throws {
        let qubits = try Checks.checkCounts(qubits, "a qubit of '\(name)'")
        try change { try QraceLayer.quantumCircuitAppend(circuit: $0, name: name, params: angles, qubits: qubits) }
    }

    /// Applies a gate by its name, with angles written as OpenQASM 3 writes them: `theta`, or `2 * theta + pi / 2`. A
    /// name in them that the program does not have is a new parameter of the circuit.
    public mutating func append(_ name: String, expressions: [String], qubits: some Sequence<Int>) throws {
        let qubits = try Checks.checkCounts(qubits, "a qubit of '\(name)'")
        try change {
            try QraceLayer.quantumCircuitAppendExpressions(
                circuit: $0, name: name, params: expressions, qubits: qubits)
        }
    }

    /// Measures a qubit into a bit.
    public mutating func measure(_ qubit: Int, _ clbit: Int) throws {
        let qubit = try Checks.checkCount(qubit, "a qubit to measure")
        let clbit = try Checks.checkCount(clbit, "a bit to measure into")
        try change { try QraceLayer.quantumCircuitMeasure(circuit: $0, qubit: qubit, clbit: clbit) }
    }

    /// Measures each qubit of a list into the bit at its place in the other: `measure([0, 1], [0, 1])`. If one cannot
    /// be measured, none is.
    public mutating func measure(_ qubits: some Sequence<Int>, _ clbits: some Sequence<Int>) throws {
        let (qubits, clbits) = (Array(qubits), Array(clbits))
        guard qubits.count == clbits.count else {
            throw QraceError(
                .invalidInput,
                "invalid input: \(qubits.count) qubits cannot be measured into \(clbits.count) bits"
            )
        }
        var measured = self
        for (qubit, clbit) in zip(qubits, clbits) {
            try measured.measure(qubit, clbit)
        }
        self = measured
    }

    /// Measures every qubit into a new register of bits, `meas`, after a barrier.
    public mutating func measureAll() throws {
        try change { try QraceLayer.quantumCircuitMeasureAll(circuit: $0) }
    }

    /// Puts a qubit back to 0.
    public mutating func reset(_ qubit: Int) throws {
        let qubit = try Checks.checkCount(qubit, "a qubit to reset")
        try change { try QraceLayer.quantumCircuitReset(circuit: $0, qubit: qubit) }
    }

    /// Puts a barrier on these qubits, or on all of them if none is given.
    public mutating func barrier(_ qubits: Int...) throws {
        try barrier(qubits)
    }

    /// Puts a barrier on the qubits of a list, or on all of them if it is empty.
    public mutating func barrier(_ qubits: some Sequence<Int>) throws {
        let qubits = try Checks.checkCounts(qubits, "a qubit of a barrier")
        try change { try QraceLayer.quantumCircuitBarrier(circuit: $0, qubits: qubits) }
    }

    /// Makes a qubit wait. A unit is `ns`, `us`, `ms` or `s`.
    public mutating func delay(_ duration: Double, _ qubit: Int, unit: String) throws {
        try delay(duration, [qubit], unit: unit)
    }

    /// Makes each qubit of a list wait, or all of them if it is empty. A unit is `ns`, `us`, `ms` or `s`.
    public mutating func delay(_ duration: Double, _ qubits: some Sequence<Int>, unit: String) throws {
        let qubits = try Checks.checkCounts(qubits, "a qubit of a delay")
        try change {
            try QraceLayer.quantumCircuitDelay(circuit: $0, duration: duration, qubits: qubits, unit: unit)
        }
    }

    /// Makes a circuit with these parameters given values: `assignParameters(["theta": 0.5])`. The others stay
    /// parameters.
    public func assignParameters(_ values: [String: Double]) throws -> QuantumCircuit {
        QuantumCircuit(
            try QraceLayer.quantumCircuitAssignParameters(
                circuit: handle, names: Array(values.keys), values: Array(values.values)))
    }

    /// Makes a circuit of this one with another after it. Qubit n of the other is the n-th of `qubits`, and its bit n
    /// the n-th of `clbits`: `compose(other, qubits: [2, 0])`. With none given, they are the first of this circuit's.
    public func compose(
        _ other: QuantumCircuit,
        qubits: some Sequence<Int> = [],
        clbits: some Sequence<Int> = []
    ) throws -> QuantumCircuit {
        QuantumCircuit(
            try QraceLayer.quantumCircuitCompose(
                circuit: handle,
                other: other.handle,
                qubits: try Checks.checkCounts(qubits, "a qubit to compose on"),
                clbits: try Checks.checkCounts(clbits, "a bit to compose on")
            )
        )
    }

    /// Makes the circuit that undoes this one: the inverse of each gate, the last first.
    public func inverse() throws -> QuantumCircuit {
        QuantumCircuit(try QraceLayer.quantumCircuitInverse(circuit: handle))
    }

    /// Makes the circuit that does what this one does where `numCtrlQubits` more qubits are all 1. They are its first
    /// qubits, in a register `control`.
    public func control(_ numCtrlQubits: Int = 1) throws -> QuantumCircuit {
        let numCtrlQubits = try Checks.checkCount(numCtrlQubits, "numCtrlQubits")
        return QuantumCircuit(try QraceLayer.quantumCircuitControl(circuit: handle, numCtrlQubits: numCtrlQubits))
    }

    /// Makes the circuit that does this one `exponent` times, or its inverse if that is below 0.
    public func power(_ exponent: Int) throws -> QuantumCircuit {
        let exponent = try Checks.checkInt32(exponent, "exponent")
        return QuantumCircuit(try QraceLayer.quantumCircuitPower(circuit: handle, exponent: exponent))
    }

    /// Counts the steps the circuit takes if operations on different qubits are done at once.
    public func depth() throws -> Int {
        try QraceLayer.quantumCircuitDepth(circuit: handle)
    }

    /// Counts the gates, measurements, resets and delays of the circuit.
    public func size() throws -> Int {
        try QraceLayer.quantumCircuitSize(circuit: handle)
    }

    /// Counts each operation of the circuit, by name.
    public func countOps() throws -> [String: Int] {
        try readCounts(try QraceLayer.quantumCircuitCountOps(circuit: handle))
    }

    /// Lists what the circuit does: its loops are run, and its definitions opened down to the gates.
    public func instructions() throws -> [Instruction] {
        try Instruction.readAll(try QraceLayer.quantumCircuitGetInstructions(circuit: handle))
    }

    /// Writes the circuit as the text of an OpenQASM 3 program.
    public func toQASM() -> String {
        readInfallibly { try QraceLayer.quantumCircuitToQasm(circuit: handle)! }
    }

    /// Makes a change to the circuit, to one of its own if a copy has the same.
    private mutating func change(_ change: (QraceLayer.QuantumCircuit) throws -> Void) throws {
        if !isKnownUniquelyReferenced(&handle) {
            handle = try QraceLayer.quantumCircuitCopy(circuit: handle)
        }
        try change(handle)
    }
}
