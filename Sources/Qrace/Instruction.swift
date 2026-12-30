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

/// One thing a circuit does.
public struct Instruction: Hashable, Sendable {
    /// The name of a gate, or `gphase`, `measure`, `reset`, `barrier`, `delay`, `set_bit` or `if_else`.
    public let name: String
    /// The angles in radians, the seconds of a delay, or the 0 or 1 that a bit is set to.
    public let params: [Double]
    /// The qubits it is on: the controls of a gate and then its targets.
    public let qubits: [Int]
    /// The bits it writes, after those that an `if_else` reads.
    public let clbits: [Int]
    /// What an `if_else` is decided by, and nil for any other instruction.
    public let condition: Condition?
    /// What an `if_else` does if its condition holds.
    public let ifBlock: [Instruction]
    /// What it does if not.
    public let elseBlock: [Instruction]

    private init(_ handle: QraceLayer.Instructions, _ index: Int) throws {
        name = try QraceLayer.instructionsGetName(instructions: handle, index: index)!
        params = try QraceLayer.instructionsGetParams(instructions: handle, index: index)
        qubits = try QraceLayer.instructionsGetQubits(instructions: handle, index: index)
        clbits = try QraceLayer.instructionsGetClbits(instructions: handle, index: index)
        condition = try Condition(handle, index)
        ifBlock = try Self.readAll(try QraceLayer.instructionsGetIfBlock(instructions: handle, index: index))
        elseBlock = try Self.readAll(try QraceLayer.instructionsGetElseBlock(instructions: handle, index: index))
    }

    /// Copies instructions out of the library.
    static func readAll(_ handle: QraceLayer.Instructions) throws -> [Instruction] {
        try (0..<QraceLayer.instructionsGetCount(instructions: handle)).map { try Instruction(handle, $0) }
    }
}

/// What an `if_else` asks of bits: whether the number they make is one of some.
public struct Condition: Hashable, Sendable {
    /// The bits, the first of them the lowest bit of the number.
    public let clbits: [Int]
    /// The numbers it holds for.
    public let values: [Int]

    fileprivate init?(_ handle: QraceLayer.Instructions, _ index: Int) throws {
        clbits = try QraceLayer.instructionsGetConditionClbits(instructions: handle, index: index)
        values = try QraceLayer.instructionsGetConditionValues(instructions: handle, index: index).map { Int($0) }
        if clbits.isEmpty {
            return nil
        }
    }
}
