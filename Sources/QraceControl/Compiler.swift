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


/// How a program is compiled.
public struct CompileOptions: Sendable {
    /// How many times the program is run.
    public var repetitions: Int
    /// The value of each `input` of the program, by name.
    public var inputs: [String: Input]
    /// The text of each file the program includes, by the name it is included as.
    public var includes: [String: String]
    /// How long `1dt` is, in seconds.
    public var timeStep: Double?
    /// The most operations the program may come to. There is no limit if left out.
    public var maxOperations: Int?
    /// How a `for` that the instrument can loop over is written: as a loop, if `nil`, or pass after pass.
    public var loopStrategy: LoopStrategy?

    public init(
        repetitions: Int = 1,
        inputs: [String: Input] = [:],
        includes: [String: String] = [:],
        timeStep: Double? = nil,
        maxOperations: Int? = nil,
        loopStrategy: LoopStrategy? = nil
    ) {
        self.repetitions = repetitions
        self.inputs = inputs
        self.includes = includes
        self.timeStep = timeStep
        self.maxOperations = maxOperations
        self.loopStrategy = loopStrategy
    }

    /// Copies the options into the library.
    func makeHandle() throws -> QraceControlLayer.ConversionOptions {
        let handle = try QraceControlLayer.conversionOptionsNew()
        for (name, input) in inputs {
            try input.add(to: handle, name: name)
        }
        for (name, text) in includes {
            try QraceControlLayer.conversionOptionsAddInclude(options: handle, name: name, text: text)
        }
        if let timeStep {
            try QraceControlLayer.conversionOptionsSetTimeStep(options: handle, timeStep: timeStep)
        }
        if let loopStrategy {
            try QraceControlLayer.conversionOptionsSetLoopStrategy(options: handle, strategy: UInt32(loopStrategy.rawValue))
        }
        if let maxOperations {
            let count = try Checks.checkCount(maxOperations, "maxOperations")
            try QraceControlLayer.conversionOptionsSetMaxOperations(options: handle, maxOperations: UInt64(count))
        }
        return handle
    }
}

/// Compiles an OpenQASM 3 program for a chip and the clusters that are wired to it. What it gives is run with
/// ``Cluster/run(_:timeout:)``.
public func compile(
    _ program: String,
    device: DeviceConfig,
    hardware: HardwareConfig,
    options: CompileOptions = CompileOptions()
) throws -> CompiledInstructions {
    let repetitions = try Checks.checkCount(options.repetitions, "repetitions")
    let optionsHandle = try options.makeHandle()
    let compiled = try QraceControlLayer.compile(
        qasm: program,
        device: device.handle,
        hardware: hardware.handle,
        repetitions: repetitions,
        options: optionsHandle
    )
    return try CompiledInstructions(compiled)
}

/// Converts an OpenQASM 3 program to a schedule of gates, run as many times as the options say, which
/// `compileToDevice` takes. A `durationof` or a `stretch` of gates needs the `device`.
public func convertToSchedule(
    _ program: String,
    options: CompileOptions = CompileOptions(),
    device: DeviceConfig? = nil
) throws -> Schedule {
    let optionsHandle = try options.makeHandle()
    if let device {
        try QraceControlLayer.conversionOptionsSetDevice(options: optionsHandle, device: device.handle)
    }
    let converted = try QraceControlLayer.convertToSchedule(qasm: program, options: optionsHandle)
    return try Schedule(converted).withRepetitions(options.repetitions)
}
