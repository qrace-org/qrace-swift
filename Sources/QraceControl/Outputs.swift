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



/// An `output` variable of a program.
public struct OutputResult: Equatable, Sendable {
    /// The values repetition by repetition.
    public enum Values: Equatable, Sendable {
        /// Of a `bool` or a `bit`.
        case booleans([Bool])
        /// Of an `int` or a `uint`.
        case integers([Int])
        /// Of a `float` or an `angle`.
        case numbers([Double])
    }

    public let kind: OutputType
    /// The width in bits it is declared with, or `nil`.
    public let width: Int?
    /// Empty for one value.
    public let shape: [Int]
    public let values: Values

    init(_ output: QraceControlLayer.Output) {
        kind = OutputType(rawValue: output.outputType.rawValue)!
        width = output.width == 0 ? nil : Int(output.width)
        shape = output.shape
        values =
            switch kind {
            case .bool, .bit: .booleans(output.bools)
            case .int, .uint: .integers(output.integers.map { Int($0) })
            case .float, .angle: .numbers(output.floats)
            }
    }
}

/// Works out the `output` variables of a program from the results of a run of it, and gives each by its name. The
/// other arguments are those the program was compiled with.
public func computeOutputs(
    _ program: String,
    results: [String: AcquisitionResult],
    repetitions: Int,
    inputs: [String: Input] = [:],
    includes: [String: String] = [:],
    timeStep: Double? = nil,
    device: DeviceConfig? = nil,
    loopStrategy: LoopStrategy? = nil
) throws -> [String: OutputResult] {
    let options = try CompileOptions(
        inputs: inputs, includes: includes, timeStep: timeStep, loopStrategy: loopStrategy
    ).makeHandle()
    if let device {
        try QraceControlLayer.conversionOptionsSetDevice(options: options, device: device.handle)
    }
    let outputs = try QraceControlLayer.computeOutputs(
        qasm: program,
        options: options,
        results: AcquisitionResult.writeAll(results),
        repetitions: Checks.checkCount(repetitions, "repetitions")
    )
    var read: [String: OutputResult] = [:]
    for index in 0..<(try QraceControlLayer.outputsGetCount(outputs: outputs)) {
        let output = try QraceControlLayer.outputsGet(outputs: outputs, index: index)
        read[output.name!] = OutputResult(output)
    }
    return read
}

/// Joins the bits of a register of the results into one number for each repetition: bit `k` of it is what
/// `register[k]` was measured as.
public func joinBits(_ results: [String: AcquisitionResult], register: String) throws -> [UInt64] {
    let numbers = try QraceControlLayer.qbloxJoinBits(
        results: AcquisitionResult.writeAll(results), register: register)
    return try QraceControlLayer.numbersGet(numbers: numbers)
}
