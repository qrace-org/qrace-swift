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

import Foundation

/// What a program declares.
public struct ProgramSummary: Equatable, Sendable, Decodable {
    public struct Register: Equatable, Sendable, Decodable {
        public let name: String
        public let size: Int
        public let isGlobal: Bool
    }

    /// A `defcal`.
    public struct Calibration: Equatable, Sendable, Decodable {
        public let name: String
        public let qubits: [String]
        public let argumentCount: Int
        public let hasResult: Bool
    }

    public struct Extern: Equatable, Sendable, Decodable {
        public let name: String
        public let argumentCount: Int
    }

    public let qubitRegisters: [Register]
    public let bitRegisters: [Register]
    /// The highest hardware qubit the program names, or `nil` if it names none.
    public let highestHardwareQubit: Int?
    public let calibrations: [Calibration]
    public let externs: [Extern]
    /// The names of its frames.
    public let frames: [String]
}

/// Reads what a program, and the files it includes, declare, without converting it. Registers of any size are
/// reported, and what a conversion would refuse is not looked for.
public func inspectProgram(_ program: String, includes: [String: String] = [:]) throws -> ProgramSummary {
    let options = try CompileOptions(includes: includes).makeHandle()
    let json = try QraceControlLayer.qasmInspect(qasm: program, options: options)!
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    return try decoder.decode(ProgramSummary.self, from: Data(json.utf8))
}
