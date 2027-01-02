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
//
// Generated from the abi.json of qrace_control by qrace-control-bindgen. Do not edit.

import CQraceControl

extension QraceControlLayer {
    /// The version of the library this was generated from.
    static let version = "2027.1.10"

    /// The most modules an SPI rack holds: they are at the addresses 1 to 15.
    static let spiMaxModules = 15

    static func check(_ status: Int32) throws {
        if status == 0 {
            return
        }
        throw LibraryFailure.make(
            status: Status.read(status),
            message: readText(qrace_control_last_error_message()) ?? "",
            line: qrace_control_last_error_line(),
            column: qrace_control_last_error_column(),
            detail: readText(qrace_control_last_error_detail())
        )
    }

    static func takeText(_ text: UnsafeMutablePointer<CChar>?) -> String? {
        defer { qrace_control_free_string(text) }
        return readText(text)
    }

    /// Writes to `*acquisition` the acquisition at `index`, from 0, in the order of the names as
    /// strings. Its pointers are valid until the acquisitions are freed.
    static func acquisitionsGet(acquisitions: Acquisitions?, index: Int) throws -> Acquisition {
        defer { withExtendedLifetime(acquisitions) {} }
        let acquisitionsNative = acquisitions?.pointer
        let indexNative = index
        var acquisitionNative = CQraceControl.QraceControlAcquisition()
        try check(qrace_control_acquisitions_get(acquisitionsNative, indexNative, &acquisitionNative))
        return Acquisition.read(acquisitionNative)
    }

    /// Writes to `*count` how many acquisitions there are.
    static func acquisitionsGetCount(acquisitions: Acquisitions?) throws -> Int {
        defer { withExtendedLifetime(acquisitions) {} }
        let acquisitionsNative = acquisitions?.pointer
        var countNative = Int()
        try check(qrace_control_acquisitions_get_count(acquisitionsNative, &countNative))
        return countNative
    }

    /// Writes to `*map` the channel map a handle holds. Its pointers are valid until the handle is
    /// freed.
    static func channelsGet(channels: Channels?) throws -> ChannelMap {
        defer { withExtendedLifetime(channels) {} }
        let channelsNative = channels?.pointer
        var mapNative = CQraceControl.QraceControlChannelMap()
        try check(qrace_control_channels_get(channelsNative, &mapNative))
        return ChannelMap.read(mapNative)
    }

    /// Reads one cluster's instructions from JSON, as `qrace_control_cluster_instructions_to_json` writes them.
    /// An attribute they do not have, or one of the wrong type, is `QRACE_CONTROL_INVALID_INPUT`. Free them with
    /// `qrace_control_cluster_instructions_free`.
    static func clusterInstructionsRead(text: String?, format: Format) throws -> ClusterInstructions {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var instructionsNative: OpaquePointer?
        try check(qrace_control_cluster_instructions_read(textNative, formatNative, &instructionsNative))
        return ClusterInstructions(instructionsNative)
    }

    /// Writes one cluster's instructions to `*json`. Free it with `qrace_control_free_string`.
    static func clusterInstructionsToJson(instructions: ClusterInstructions?) throws -> String? {
        defer { withExtendedLifetime(instructions) {} }
        let instructionsNative = instructions?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_cluster_instructions_to_json(instructionsNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Compiles an OpenQASM 3 program to instructions, to be run `repetitions` times.
    ///
    /// `options` is null, or as for `qrace_control_convert_to_schedule`. On success `*compiled` is a handle to
    /// free with `qrace_control_compiled_instructions_free`; on failure it is null.
    static func compile(
        qasm: String?,
        device: DeviceConfig?,
        hardware: HardwareConfig?,
        repetitions: UInt32,
        options: ConversionOptions?
    ) throws -> CompiledInstructions {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(device) {} }
        defer { withExtendedLifetime(hardware) {} }
        defer { withExtendedLifetime(options) {} }
        let qasmNative = try arena.copyText(qasm)
        let deviceNative = device?.pointer
        let hardwareNative = hardware?.pointer
        let repetitionsNative = repetitions
        let optionsNative = options?.pointer
        var compiledNative: OpaquePointer?
        try check(qrace_control_compile(qasmNative, deviceNative, hardwareNative, repetitionsNative, optionsNative, &compiledNative))
        return CompiledInstructions(compiledNative)
    }

    /// Compiles a schedule of gates and pulse-level operations to a timed schedule, which
    /// `qrace_control_qblox_compile` takes.
    ///
    /// On success `*timed` is a handle to free with `qrace_control_timed_schedule_free`; on failure it is null.
    static func compileToDevice(schedule: Schedule?, device: DeviceConfig?) throws -> TimedSchedule {
        defer { withExtendedLifetime(schedule) {} }
        defer { withExtendedLifetime(device) {} }
        let scheduleNative = schedule?.pointer
        let deviceNative = device?.pointer
        var timedNative: OpaquePointer?
        try check(qrace_control_compile_to_device(scheduleNative, deviceNative, &timedNative))
        return TimedSchedule(timedNative)
    }

    /// Writes to `*instructions` a handle of the instructions of the cluster `name`, which
    /// `qrace_control_qblox_prepare` takes. Free it with `qrace_control_cluster_instructions_free`. Fails with
    /// `QRACE_CONTROL_INVALID_INPUT`, and writes null, if no such cluster was compiled for.
    static func compiledInstructionsGetCluster(
        compiled: CompiledInstructions?,
        name: String?
    ) throws -> ClusterInstructions {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(compiled) {} }
        let compiledNative = compiled?.pointer
        let nameNative = try arena.copyText(name)
        var instructionsNative: OpaquePointer?
        try check(qrace_control_compiled_instructions_get_cluster(compiledNative, nameNative, &instructionsNative))
        return ClusterInstructions(instructionsNative)
    }

    /// Writes the setting at `index`, from 0, of the local oscillators outside the clusters: to
    /// `*name` what is set, `lo0.frequency`, in hertz, or `lo0.power`, and to `*value` what to set it
    /// to. The string is valid until the instructions are freed.
    static func compiledInstructionsGetGeneric(
        compiled: CompiledInstructions?,
        index: Int
    ) throws -> (name: String?, value: Double) {
        defer { withExtendedLifetime(compiled) {} }
        let compiledNative = compiled?.pointer
        let indexNative = index
        var nameNative: UnsafePointer<CChar>?
        var valueNative = Double()
        try check(qrace_control_compiled_instructions_get_generic(compiledNative, indexNative, &nameNative, &valueNative))
        return (readText(nameNative), valueNative)
    }

    /// Writes to `*count` how many settings there are of the local oscillators outside the clusters.
    static func compiledInstructionsGetGenericCount(compiled: CompiledInstructions?) throws -> Int {
        defer { withExtendedLifetime(compiled) {} }
        let compiledNative = compiled?.pointer
        var countNative = Int()
        try check(qrace_control_compiled_instructions_get_generic_count(compiledNative, &countNative))
        return countNative
    }

    /// Writes to `*name` the name of the cluster at `index`, from 0, which
    /// `qrace_control_compiled_instructions_get_cluster` takes. The string is valid until the instructions are
    /// freed.
    static func compiledInstructionsGetName(compiled: CompiledInstructions?, index: Int) throws -> String? {
        defer { withExtendedLifetime(compiled) {} }
        let compiledNative = compiled?.pointer
        let indexNative = index
        var nameNative: UnsafePointer<CChar>?
        try check(qrace_control_compiled_instructions_get_name(compiledNative, indexNative, &nameNative))
        return readText(nameNative)
    }

    /// Writes to `*count` how many clusters were compiled for.
    static func compiledInstructionsGetNameCount(compiled: CompiledInstructions?) throws -> Int {
        defer { withExtendedLifetime(compiled) {} }
        let compiledNative = compiled?.pointer
        var countNative = Int()
        try check(qrace_control_compiled_instructions_get_name_count(compiledNative, &countNative))
        return countNative
    }

    /// Writes compiled instructions to `*json`: an object from cluster name to that cluster's
    /// instructions, and beside them, under `generic`, what to set the local oscillators outside the
    /// clusters to, if any. Free it with `qrace_control_free_string`.
    static func compiledInstructionsToJson(compiled: CompiledInstructions?) throws -> String? {
        defer { withExtendedLifetime(compiled) {} }
        let compiledNative = compiled?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_compiled_instructions_to_json(compiledNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Works out the `output` variables of an OpenQASM 3 program from what a run of it measured.
    ///
    /// `results` are `count` acquisition labels and what they measured, as `qrace_control_results_get` writes
    /// them, of all the clusters that ran the program; `repetitions` is what it was compiled for,
    /// and `options` is null or those it was compiled with. On success `*outputs` is a handle to
    /// free with `qrace_control_outputs_free`; on failure it is null.
    static func computeOutputs(
        qasm: String?,
        options: ConversionOptions?,
        results: [AcquisitionResult],
        repetitions: UInt32
    ) throws -> Outputs {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(options) {} }
        let qasmNative = try arena.copyText(qasm)
        let optionsNative = options?.pointer
        let resultsNative = arena.copyArray(try results.map { try $0.makeNative(arena) })
        let countNative = try getLength("count", [results.count])
        let repetitionsNative = repetitions
        var outputsNative: OpaquePointer?
        try check(qrace_control_compute_outputs(qasmNative, optionsNative, resultsNative, countNative, repetitionsNative, &outputsNative))
        return Outputs(outputsNative)
    }

    /// Gives an `input` of the program that is a `bool`, or an array of them.
    ///
    /// With no dimensions, `dimension_count` 0, the input is the one value of `values`. Else it is an
    /// array of those dimensions, each at least 1, whose values are given one after the other, the
    /// last dimension varying fastest, and `count` of them is the product of the dimensions. A name
    /// that was given before is `QRACE_CONTROL_INVALID_INPUT`.
    static func conversionOptionsAddBools(
        options: ConversionOptions?,
        name: String?,
        values: [Bool],
        dimensions: [Int]
    ) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let nameNative = try arena.copyText(name)
        let valuesNative = arena.copyArray(values)
        let countNative = try getLength("count", [values.count])
        let dimensionsNative = arena.copyArray(dimensions)
        let dimensionCountNative = try getLength("dimension_count", [dimensions.count])
        try check(qrace_control_conversion_options_add_bools(optionsNative, nameNative, valuesNative, countNative, dimensionsNative, dimensionCountNative))
    }

    /// Gives an `input` of the program that is a number, a duration in seconds among them, or an
    /// array of them, as `qrace_control_conversion_options_add_bools` does a `bool`. A value that is not finite
    /// is `QRACE_CONTROL_INVALID_INPUT`.
    static func conversionOptionsAddFloats(
        options: ConversionOptions?,
        name: String?,
        values: [Double],
        dimensions: [Int]
    ) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let nameNative = try arena.copyText(name)
        let valuesNative = arena.copyArray(values)
        let countNative = try getLength("count", [values.count])
        let dimensionsNative = arena.copyArray(dimensions)
        let dimensionCountNative = try getLength("dimension_count", [dimensions.count])
        try check(qrace_control_conversion_options_add_floats(optionsNative, nameNative, valuesNative, countNative, dimensionsNative, dimensionCountNative))
    }

    /// Gives the text of a file the program includes, by the name it is included as. A name that was
    /// given before is `QRACE_CONTROL_INVALID_INPUT`.
    static func conversionOptionsAddInclude(options: ConversionOptions?, name: String?, text: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let nameNative = try arena.copyText(name)
        let textNative = try arena.copyText(text)
        try check(qrace_control_conversion_options_add_include(optionsNative, nameNative, textNative))
    }

    /// Gives an `input` of the program that is a whole number, or an array of them, as
    /// `qrace_control_conversion_options_add_bools` does a `bool`.
    static func conversionOptionsAddIntegers(
        options: ConversionOptions?,
        name: String?,
        values: [Int64],
        dimensions: [Int]
    ) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let nameNative = try arena.copyText(name)
        let valuesNative = arena.copyArray(values)
        let countNative = try getLength("count", [values.count])
        let dimensionsNative = arena.copyArray(dimensions)
        let dimensionCountNative = try getLength("dimension_count", [dimensions.count])
        try check(qrace_control_conversion_options_add_integers(optionsNative, nameNative, valuesNative, countNative, dimensionsNative, dimensionCountNative))
    }

    /// Makes conversion options with nothing in them, to be given what a program takes with the
    /// functions below. On success `*options` is a handle to free with `qrace_control_conversion_options_free`;
    /// on failure it is null.
    static func conversionOptionsNew() throws -> ConversionOptions {
        var optionsNative: OpaquePointer?
        try check(qrace_control_conversion_options_new(&optionsNative))
        return ConversionOptions(optionsNative)
    }

    /// Gives the device the program is for, which says how long its gates take: a `durationof` or a
    /// `stretch` of them needs it, to be converted or to have its outputs worked out. `qrace_control_compile`
    /// uses the device it compiles for, whatever is given here. The options keep a copy.
    static func conversionOptionsSetDevice(options: ConversionOptions?, device: DeviceConfig?) throws {
        defer { withExtendedLifetime(options) {} }
        defer { withExtendedLifetime(device) {} }
        let optionsNative = options?.pointer
        let deviceNative = device?.pointer
        try check(qrace_control_conversion_options_set_device(optionsNative, deviceNative))
    }

    /// Says how a `for` over a range is converted whose passes differ only in what a loop of the
    /// instrument can step: `strategy` is a `QraceControlLoopStrategy`. It is such a loop unless the
    /// strategy is `QRACE_CONTROL_LOOP_STRATEGY_UNROLLED`, which writes every loop out, pass after pass.
    static func conversionOptionsSetLoopStrategy(options: ConversionOptions?, strategy: UInt32) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let strategyNative = strategy
        try check(qrace_control_conversion_options_set_loop_strategy(optionsNative, strategyNative))
    }

    /// Sets the most operations the schedule may have; a program that needs more is
    /// `QRACE_CONTROL_STATUS_UNSUPPORTED`.
    static func conversionOptionsSetMaxOperations(options: ConversionOptions?, maxOperations: UInt64) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let maxOperationsNative = maxOperations
        try check(qrace_control_conversion_options_set_max_operations(optionsNative, maxOperationsNative))
    }

    /// Says how long `1dt` is, in seconds. What is not above 0 is refused by what converts with the
    /// options.
    static func conversionOptionsSetTimeStep(options: ConversionOptions?, timeStep: Double) throws {
        defer { withExtendedLifetime(options) {} }
        let optionsNative = options?.pointer
        let timeStepNative = timeStep
        try check(qrace_control_conversion_options_set_time_step(optionsNative, timeStepNative))
    }

    /// Converts an OpenQASM 3 program to a schedule of gates that is run once, which
    /// `qrace_control_compile_to_device` takes.
    ///
    /// `options` is null, or the values of the program's inputs and the files it includes. On success
    /// `*schedule` is a handle to free with `qrace_control_schedule_free`; on failure it is null.
    static func convertToSchedule(qasm: String?, options: ConversionOptions?) throws -> Schedule {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(options) {} }
        let qasmNative = try arena.copyText(qasm)
        let optionsNative = options?.pointer
        var scheduleNative: OpaquePointer?
        try check(qrace_control_convert_to_schedule(qasmNative, optionsNative, &scheduleNative))
        return Schedule(scheduleNative)
    }

    /// Reads a device configuration from JSON or YAML text, as `qrace_control_hardware_config_read` reads a
    /// hardware configuration. Free it with `qrace_control_device_config_free`.
    static func deviceConfigRead(text: String?, format: Format) throws -> DeviceConfig {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var configNative: OpaquePointer?
        try check(qrace_control_device_config_read(textNative, formatNative, &configNative))
        return DeviceConfig(configNative)
    }

    /// Writes a device configuration to `*json`. Free it with `qrace_control_free_string`.
    static func deviceConfigToJson(config: DeviceConfig?) throws -> String? {
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_device_config_to_json(configNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Writes the version of the library that is loaded to `*version`, as `2027.1.10`. It may be
    /// another than the one a program was compiled with. Free it with `qrace_control_free_string`.
    static func getVersion() throws -> String? {
        var versionNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_get_version(&versionNative))
        return takeText(versionNative)
    }

    /// Reads a hardware configuration from JSON or YAML text.
    ///
    /// On success `*config` is a handle to free with `qrace_control_hardware_config_free`; on failure it is
    /// null. A configuration with an attribute it should not have, one of the wrong type or one out of
    /// its range is `QRACE_CONTROL_INVALID_INPUT`.
    static func hardwareConfigRead(text: String?, format: Format) throws -> HardwareConfig {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var configNative: OpaquePointer?
        try check(qrace_control_hardware_config_read(textNative, formatNative, &configNative))
        return HardwareConfig(configNative)
    }

    /// Writes a hardware configuration to `*json`. Free it with `qrace_control_free_string`.
    static func hardwareConfigToJson(config: HardwareConfig?) throws -> String? {
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_hardware_config_to_json(configNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Writes to `*values` the numbers, and to `*length` how many there are. The array is valid until
    /// the numbers are freed, and null if there are none.
    static func numbersGet(numbers: Numbers?) throws -> [UInt64] {
        defer { withExtendedLifetime(numbers) {} }
        let numbersNative = numbers?.pointer
        var valuesNative: UnsafePointer<UInt64>?
        var lengthNative = 0
        try check(qrace_control_numbers_get(numbersNative, &valuesNative, &lengthNative))
        return readArray(valuesNative, lengthNative)
    }

    /// Makes an operation that does `body` only if the measurements with the `labels`, one at least,
    /// came to 1 as `operator`, a `QraceControlTriggerOperator`, says: with one label, if its last
    /// measurement came to 1. The body is copied.
    static func operationConditional(body: Operation?, labels: [String?], operator_: UInt32) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(body) {} }
        let bodyNative = body?.pointer
        let labelsNative = arena.copyArray(try labels.map { try arena.copyText($0) })
        let labelCountNative = try getLength("label_count", [labels.count])
        let operatorNative = operator_
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_conditional(bodyNative, labelsNative, labelCountNative, operatorNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a measurement of a qubit that, if it is found in 1, turns it to 0 with an `X`.
    /// `acq_label` and `average_segment_repetitions` are as for `qrace_control_operation_measure`.
    static func operationConditionalReset(
        qubit: String?,
        acqLabel: String?,
        averageSegmentRepetitions: Bool?
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let qubitNative = try arena.copyText(qubit)
        let acqLabelNative = try arena.copyText(acqLabel)
        let averageSegmentRepetitionsNative = arena.copyOptional(averageSegmentRepetitions)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_conditional_reset(qubitNative, acqLabelNative, averageSegmentRepetitionsNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a Gaussian with its derivative on the other quadrature. `sigma` is an eighth of the
    /// duration if it is null. The clock is not optional.
    static func operationDragPulse(
        amplitude: Double,
        beta: Double,
        duration: Double,
        port: String?,
        clock: String?,
        sigma: Double?,
        phase: Double
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let amplitudeNative = amplitude
        let betaNative = beta
        let durationNative = duration
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let sigmaNative = arena.copyOptional(sigma)
        let phaseNative = phase
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_drag_pulse(amplitudeNative, betaNative, durationNative, portNative, clockNative, sigmaNative, phaseNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a gate that is no more than its qubits: `qubits` are one for
    /// a gate on one qubit, the control and the target for `QRACE_CONTROL_GATE_CZ` and `QRACE_CONTROL_GATE_CNOT`, and
    /// one or more for `QRACE_CONTROL_GATE_H` and `QRACE_CONTROL_GATE_RESET`. `overrides` replace values of the device
    /// configuration for this gate.
    ///
    /// On success `*operation` is a handle to free with `qrace_control_operation_free`; on failure it is null.
    /// Each function that makes an operation does so, and fails with `QRACE_CONTROL_INVALID_INPUT` for a value
    /// the operation cannot have.
    static func operationGate(gate: Gate, qubits: [String?], overrides: [DeviceOverride]) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let gateNative = gate.native
        let qubitsNative = arena.copyArray(try qubits.map { try arena.copyText($0) })
        let qubitCountNative = try getLength("qubit_count", [qubits.count])
        let overridesNative = arena.copyArray(try overrides.map { try $0.makeNative(arena) })
        let overrideCountNative = try getLength("override_count", [overrides.count])
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_gate(gateNative, qubitsNative, qubitCountNative, overridesNative, overrideCountNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a Gaussian. `sigma` is an eighth of the duration if it is null.
    static func operationGaussPulse(
        amplitude: Double,
        duration: Double,
        port: String?,
        clock: String?,
        sigma: Double?,
        phase: Double
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let amplitudeNative = amplitude
        let durationNative = duration
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let sigmaNative = arena.copyOptional(sigma)
        let phaseNative = phase
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_gauss_pulse(amplitudeNative, durationNative, portNative, clockNative, sigmaNative, phaseNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes nothing, for `duration` seconds.
    static func operationIdlePulse(duration: Double) throws -> Operation {
        let durationNative = duration
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_idle_pulse(durationNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes an integration of the input against weights: real ones for each path, spread evenly
    /// over `duration`, or a square window if they are null. A null `duration` is a nanosecond per
    /// weight. Its repetitions are averaged unless `average_segment_repetitions` points to false.
    static func operationIqIntegration(
        port: String?,
        clock: String?,
        duration: Double?,
        acqLabel: String?,
        weightsA: [Double],
        weightsB: [Double],
        averageSegmentRepetitions: Bool?
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let durationNative = arena.copyOptional(duration)
        let acqLabelNative = try arena.copyText(acqLabel)
        let weightsANative = arena.copyArray(weightsA)
        let weightsBNative = arena.copyArray(weightsB)
        let weightsCountNative = try getLength("weights_count", [weightsA.count, weightsB.count])
        let averageSegmentRepetitionsNative = arena.copyOptional(averageSegmentRepetitions)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_iq_integration(portNative, clockNative, durationNative, acqLabelNative, weightsANative, weightsBNative, weightsCountNative, averageSegmentRepetitionsNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes an operation that does `body` `repetitions` times, one after the other, as `strategy`,
    /// a `QraceControlLoopStrategy`, says. The body is copied.
    static func operationLoop(body: Operation?, repetitions: UInt32, strategy: UInt32) throws -> Operation {
        defer { withExtendedLifetime(body) {} }
        let bodyNative = body?.pointer
        let repetitionsNative = repetitions
        let strategyNative = strategy
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_loop(bodyNative, repetitionsNative, strategyNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a digital output high for a while.
    static func operationMarkerPulse(
        duration: Double,
        port: String?,
        clock: String?,
        fineStartDelay: Double,
        fineEndDelay: Double
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let durationNative = duration
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let fineStartDelayNative = fineStartDelay
        let fineEndDelayNative = fineEndDelay
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_marker_pulse(durationNative, portNative, clockNative, fineStartDelayNative, fineEndDelayNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a measurement of qubits. The result is returned under `acq_label`, the device's if it is
    /// null, by the protocol `acq_protocol`, such as `ThresholdedAcquisition`, `SSBIntegrationComplex`
    /// if it is null. Its repetitions are averaged unless `average_segment_repetitions` points to
    /// false. `feedback_trigger_label` is the name its result is sent under to a conditional
    /// operation, or null.
    static func operationMeasure(
        qubits: [String?],
        acqLabel: String?,
        acqProtocol: String?,
        averageSegmentRepetitions: Bool?,
        feedbackTriggerLabel: String?,
        overrides: [DeviceOverride]
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let qubitsNative = arena.copyArray(try qubits.map { try arena.copyText($0) })
        let qubitCountNative = try getLength("qubit_count", [qubits.count])
        let acqLabelNative = try arena.copyText(acqLabel)
        let acqProtocolNative = try arena.copyText(acqProtocol)
        let averageSegmentRepetitionsNative = arena.copyOptional(averageSegmentRepetitions)
        let feedbackTriggerLabelNative = try arena.copyText(feedbackTriggerLabel)
        let overridesNative = arena.copyArray(try overrides.map { try $0.makeNative(arena) })
        let overrideCountNative = try getLength("override_count", [overrides.count])
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_measure(qubitsNative, qubitCountNative, acqLabelNative, acqProtocolNative, averageSegmentRepetitionsNative, feedbackTriggerLabelNative, overridesNative, overrideCountNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a pulse of `count` samples, each at its time in `t_samples` from the start of the
    /// pulse, interpolated onto the instrument's time grid as `interpolation`, a
    /// `QraceControlInterpolation`, says. `amplitude` scales them; null is 1.
    static func operationNumericalPulse(
        samples: [Complex],
        tSamples: [Double],
        port: String?,
        clock: String?,
        amplitude: Complex?,
        interpolation: UInt32,
        phase: Double
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let samplesNative = arena.copyArray(try samples.map { try $0.makeNative(arena) })
        let tSamplesNative = arena.copyArray(tSamples)
        let countNative = try getLength("count", [samples.count, tSamples.count])
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let amplitudeNative = arena.copyOptional(try amplitude.map { try $0.makeNative(arena) })
        let interpolationNative = interpolation
        let phaseNative = phase
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_numerical_pulse(samplesNative, tSamplesNative, countNative, portNative, clockNative, amplitudeNative, interpolationNative, phaseNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a line from zero to the amplitude.
    static func operationRampPulse(
        amplitude: Double,
        duration: Double,
        port: String?,
        clock: String?,
        phase: Double
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let amplitudeNative = amplitude
        let durationNative = duration
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let phaseNative = phase
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_ramp_pulse(amplitudeNative, durationNative, portNative, clockNative, phaseNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a reading of the phase a clock has by then, under a name.
    static func operationReadClockPhase(clock: String?, reading: String?) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let clockNative = try arena.copyText(clock)
        let readingNative = try arena.copyText(reading)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_read_clock_phase(clockNative, readingNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a reset of the phase of a clock to 0.
    static func operationResetClockPhase(clock: String?) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let clockNative = try arena.copyText(clock)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_reset_clock_phase(clockNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a rotation by `theta` about the axis in the equator at the angle `phi` from x.
    static func operationRxy(
        theta: Double,
        phi: Double,
        qubit: String?,
        overrides: [DeviceOverride]
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let thetaNative = theta
        let phiNative = phi
        let qubitNative = try arena.copyText(qubit)
        let overridesNative = arena.copyArray(try overrides.map { try $0.makeNative(arena) })
        let overrideCountNative = try getLength("override_count", [overrides.count])
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_rxy(thetaNative, phiNative, qubitNative, overridesNative, overrideCountNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a rotation by `theta` about z.
    static func operationRz(theta: Double, qubit: String?, overrides: [DeviceOverride]) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let thetaNative = theta
        let qubitNative = try arena.copyText(qubit)
        let overridesNative = arena.copyArray(try overrides.map { try $0.makeNative(arena) })
        let overrideCountNative = try getLength("override_count", [overrides.count])
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_rz(thetaNative, qubitNative, overridesNative, overrideCountNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a schedule an operation of another, done as one. It is copied.
    static func operationSchedule(schedule: Schedule?) throws -> Operation {
        defer { withExtendedLifetime(schedule) {} }
        let scheduleNative = schedule?.pointer
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_schedule(scheduleNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a setting of the frequency of a clock; a null `frequency` returns it to its own.
    static func operationSetClockFrequency(clock: String?, frequency: Double?) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let clockNative = try arena.copyText(clock)
        let frequencyNative = arena.copyOptional(frequency)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_set_clock_frequency(clockNative, frequencyNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a setting of the phase of a clock, whatever it was shifted by before.
    static func operationSetClockPhase(phase: Double, clock: String?) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let phaseNative = phase
        let clockNative = try arena.copyText(clock)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_set_clock_phase(phaseNative, clockNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a setting of the phase of a clock to `phase` degrees and each of the `count`
    /// readings times its factor.
    static func operationSetClockPhaseByReadings(
        phase: Double,
        clock: String?,
        names: [String?],
        factors: [Double]
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let phaseNative = phase
        let clockNative = try arena.copyText(clock)
        let namesNative = arena.copyArray(try names.map { try arena.copyText($0) })
        let factorsNative = arena.copyArray(factors)
        let countNative = try getLength("count", [names.count, factors.count])
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_set_clock_phase_by_readings(phaseNative, clockNative, namesNative, factorsNative, countNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a shift of the phase of a clock.
    static func operationShiftClockPhase(phaseShift: Double, clock: String?) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let phaseShiftNative = phaseShift
        let clockNative = try arena.copyText(clock)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_shift_clock_phase(phaseShiftNative, clockNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a shift of the phase of a clock by `phase_shift` degrees and by each of the `count`
    /// readings times its factor.
    static func operationShiftClockPhaseByReadings(
        phaseShift: Double,
        clock: String?,
        names: [String?],
        factors: [Double]
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let phaseShiftNative = phaseShift
        let clockNative = try arena.copyText(clock)
        let namesNative = arena.copyArray(try names.map { try arena.copyText($0) })
        let factorsNative = arena.copyArray(factors)
        let countNative = try getLength("count", [names.count, factors.count])
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_shift_clock_phase_by_readings(phaseShiftNative, clockNative, namesNative, factorsNative, countNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a square with Hann-shaped edges.
    static func operationSoftSquarePulse(
        amplitude: Double,
        duration: Double,
        port: String?,
        clock: String?,
        phase: Double
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let amplitudeNative = amplitude
        let durationNative = duration
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let phaseNative = phase
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_soft_square_pulse(amplitudeNative, durationNative, portNative, clockNative, phaseNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a pulse of a constant amplitude. A null `clock` is `cl0.baseband`, as for each pulse
    /// that has a default clock.
    static func operationSquarePulse(
        amplitude: Complex,
        duration: Double,
        port: String?,
        clock: String?,
        phase: Double
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let amplitudeNative = try amplitude.makeNative(arena)
        let durationNative = duration
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let phaseNative = phase
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_square_pulse(amplitudeNative, durationNative, portNative, clockNative, phaseNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a pulse of which a parameter steps each pass of the loop it is in: what `operation`
    /// is given in the first pass, and `step` more in each pass after it. The parameter is the
    /// amplitude of a pulse, the frequency of a `SetClockFrequency` in Hz, the shift of a
    /// `ShiftClockPhase` in degrees, or the duration of an `IdlePulse` in seconds. `operation` is
    /// copied.
    static func operationStepped(operation: Operation?, step: Double) throws -> Operation {
        defer { withExtendedLifetime(operation) {} }
        let operationNative = operation?.pointer
        let stepNative = step
        var steppedNative: OpaquePointer?
        try check(qrace_control_operation_stepped(operationNative, stepNative, &steppedNative))
        return Operation(steppedNative)
    }

    /// Makes a wait of `duration` seconds and of each of the `count` stretches times its factor,
    /// which compiling for a device solves.
    static func operationStretchDelay(duration: Double, names: [String?], factors: [Double]) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let durationNative = duration
        let namesNative = arena.copyArray(try names.map { try arena.copyText($0) })
        let factorsNative = arena.copyArray(factors)
        let countNative = try getLength("count", [names.count, factors.count])
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_stretch_delay(durationNative, namesNative, factorsNative, countNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a point where lines meet, which the lines with a stretch end at.
    static func operationSynchronize() throws -> Operation {
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_synchronize(&operationNative))
        return Operation(operationNative)
    }

    /// Makes an integration of the input whose result, rotated by `acq_rotation` degrees, is
    /// compared with `acq_threshold`. `feedback_trigger_label` is the name the result is sent under
    /// to a conditional operation, or null.
    static func operationThresholdedIqIntegration(
        port: String?,
        clock: String?,
        duration: Double,
        acqLabel: String?,
        acqRotation: Double,
        acqThreshold: Double,
        averageSegmentRepetitions: Bool?,
        feedbackTriggerLabel: String?
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let durationNative = duration
        let acqLabelNative = try arena.copyText(acqLabel)
        let acqRotationNative = acqRotation
        let acqThresholdNative = acqThreshold
        let averageSegmentRepetitionsNative = arena.copyOptional(averageSegmentRepetitions)
        let feedbackTriggerLabelNative = try arena.copyText(feedbackTriggerLabel)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_thresholded_iq_integration(portNative, clockNative, durationNative, acqLabelNative, acqRotationNative, acqThresholdNative, averageSegmentRepetitionsNative, feedbackTriggerLabelNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a count of the triggers on an input compared with `threshold`: 1 for the counts
    /// `feedback_trigger_condition`, a `QraceControlTriggerCondition`, names.
    static func operationThresholdedTriggerCount(
        port: String?,
        clock: String?,
        duration: Double,
        threshold: UInt32,
        feedbackTriggerCondition: UInt32,
        acqLabel: String?,
        averageSegmentRepetitions: Bool?,
        feedbackTriggerLabel: String?
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let durationNative = duration
        let thresholdNative = threshold
        let feedbackTriggerConditionNative = feedbackTriggerCondition
        let acqLabelNative = try arena.copyText(acqLabel)
        let averageSegmentRepetitionsNative = arena.copyOptional(averageSegmentRepetitions)
        let feedbackTriggerLabelNative = try arena.copyText(feedbackTriggerLabel)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_thresholded_trigger_count(portNative, clockNative, durationNative, thresholdNative, feedbackTriggerConditionNative, acqLabelNative, averageSegmentRepetitionsNative, feedbackTriggerLabelNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes the mark of the instant that time tags with `QRACE_CONTROL_TIME_REF_TIMESTAMP` are counted from.
    static func operationTimestamp(port: String?, clock: String?) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_timestamp(portNative, clockNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a record of the time of one trigger on an input: the one `time_source`, a
    /// `QraceControlTimeSource`, names, counted from what `time_ref`, a `QraceControlTimeRef`, names. A null clock is
    /// `digital`, as for each operation on a digital port. `time_ref_port` is the port whose first
    /// trigger the time is counted from with `QRACE_CONTROL_TIME_REF_PORT`, and null otherwise.
    static func operationTimetag(
        duration: Double,
        port: String?,
        clock: String?,
        acqLabel: String?,
        averageSegmentRepetitions: Bool?,
        timeSource: UInt32,
        timeRef: UInt32,
        timeRefPort: String?,
        fineStartDelay: Double,
        fineEndDelay: Double
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let durationNative = duration
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let acqLabelNative = try arena.copyText(acqLabel)
        let averageSegmentRepetitionsNative = arena.copyOptional(averageSegmentRepetitions)
        let timeSourceNative = timeSource
        let timeRefNative = timeRef
        let timeRefPortNative = try arena.copyText(timeRefPort)
        let fineStartDelayNative = fineStartDelay
        let fineEndDelayNative = fineEndDelay
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_timetag(durationNative, portNative, clockNative, acqLabelNative, averageSegmentRepetitionsNative, timeSourceNative, timeRefNative, timeRefPortNative, fineStartDelayNative, fineEndDelayNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a record of the times of all the triggers on an input, as `qrace_control_operation_timetag`
    /// counts them.
    static func operationTimetagTrace(
        duration: Double,
        port: String?,
        clock: String?,
        acqLabel: String?,
        timeRef: UInt32,
        timeRefPort: String?,
        fineStartDelay: Double,
        fineEndDelay: Double
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let durationNative = duration
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let acqLabelNative = try arena.copyText(acqLabel)
        let timeRefNative = timeRef
        let timeRefPortNative = try arena.copyText(timeRefPort)
        let fineStartDelayNative = fineStartDelay
        let fineEndDelayNative = fineEndDelay
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_timetag_trace(durationNative, portNative, clockNative, acqLabelNative, timeRefNative, timeRefPortNative, fineStartDelayNative, fineEndDelayNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a recording of the raw input.
    static func operationTrace(duration: Double, port: String?, clock: String?, acqLabel: String?) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let durationNative = duration
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let acqLabelNative = try arena.copyText(acqLabel)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_trace(durationNative, portNative, clockNative, acqLabelNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a count of the triggers on an input. The window opens `fine_start_delay` seconds after
    /// the operation starts and closes `fine_end_delay` seconds after it ends, finer than a
    /// nanosecond.
    static func operationTriggerCount(
        port: String?,
        clock: String?,
        duration: Double,
        acqLabel: String?,
        averageSegmentRepetitions: Bool?,
        fineStartDelay: Double,
        fineEndDelay: Double
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let durationNative = duration
        let acqLabelNative = try arena.copyText(acqLabel)
        let averageSegmentRepetitionsNative = arena.copyOptional(averageSegmentRepetitions)
        let fineStartDelayNative = fineStartDelay
        let fineEndDelayNative = fineEndDelay
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_trigger_count(portNative, clockNative, durationNative, acqLabelNative, averageSegmentRepetitionsNative, fineStartDelayNative, fineEndDelayNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a count of the triggers on an input that keeps how many repetitions had each count.
    static func operationTriggerCountDistribution(
        port: String?,
        clock: String?,
        duration: Double,
        acqLabel: String?,
        fineStartDelay: Double,
        fineEndDelay: Double
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        let durationNative = duration
        let acqLabelNative = try arena.copyText(acqLabel)
        let fineStartDelayNative = fineStartDelay
        let fineEndDelayNative = fineEndDelay
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_trigger_count_distribution(portNative, clockNative, durationNative, acqLabelNative, fineStartDelayNative, fineEndDelayNative, &operationNative))
        return Operation(operationNative)
    }

    /// Makes a constant output level, which holds until it is set again.
    static func operationVoltageOffset(
        offsetPathI: Double,
        offsetPathQ: Double,
        port: String?,
        clock: String?
    ) throws -> Operation {
        let arena = Arena()
        defer { arena.free() }
        let offsetPathINative = offsetPathI
        let offsetPathQNative = offsetPathQ
        let portNative = try arena.copyText(port)
        let clockNative = try arena.copyText(clock)
        var operationNative: OpaquePointer?
        try check(qrace_control_operation_voltage_offset(offsetPathINative, offsetPathQNative, portNative, clockNative, &operationNative))
        return Operation(operationNative)
    }

    /// Writes to `*output` the output at `index`, from 0; they are in the order of their names as
    /// strings. Its pointers are valid until the outputs are freed.
    static func outputsGet(outputs: Outputs?, index: Int) throws -> Output {
        defer { withExtendedLifetime(outputs) {} }
        let outputsNative = outputs?.pointer
        let indexNative = index
        var outputNative = CQraceControl.QraceControlOutput()
        try check(qrace_control_outputs_get(outputsNative, indexNative, &outputNative))
        return Output.read(outputNative)
    }

    /// Writes to `*count` how many outputs there are.
    static func outputsGetCount(outputs: Outputs?) throws -> Int {
        defer { withExtendedLifetime(outputs) {} }
        let outputsNative = outputs?.pointer
        var countNative = Int()
        try check(qrace_control_outputs_get_count(outputsNative, &countNative))
        return countNative
    }

    /// Reads what a program, and the files it includes, declare, without converting it.
    ///
    /// `options` is null, or gives the files the program includes. `*json` becomes an object of
    /// `qubit_registers` and `bit_registers` (each `name`, `size`, `is_global`),
    /// `highest_hardware_qubit` (a number or null), `calibrations` (`name`, `qubits`,
    /// `argument_count`, `has_result`), `externs` (`name`, `argument_count`) and `frames` (names).
    /// Free it with
    /// `qrace_control_free_string`.
    static func qasmInspect(qasm: String?, options: ConversionOptions?) throws -> String? {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(options) {} }
        let qasmNative = try arena.copyText(qasm)
        let optionsNative = options?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_qasm_inspect(qasmNative, optionsNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Parses an OpenQASM 3 program.
    ///
    /// `*json` becomes the syntax tree, in the shape of the Python package `openqasm3`: each node
    /// an object with its type under `node`. Free it with `qrace_control_free_string`.
    static func qasmParse(qasm: String?) throws -> String? {
        let arena = Arena()
        defer { arena.free() }
        let qasmNative = try arena.copyText(qasm)
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_qasm_parse(qasmNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Arms the sequencers of prepared instructions, to be started by
    /// `qrace_control_qblox_start_all_sequencers`. Anything still running on the cluster is stopped first,
    /// and what the sequencers acquired before is cleared. Clusters joined by SYNQ play together
    /// when each is armed before any is started.
    static func qbloxArm(cluster: QbloxCluster?, instructions: ClusterInstructions?) throws {
        defer { withExtendedLifetime(cluster) {} }
        defer { withExtendedLifetime(instructions) {} }
        let clusterNative = cluster?.pointer
        let instructionsNative = instructions?.pointer
        try check(qrace_control_qblox_arm(clusterNative, instructionsNative))
    }

    /// Readies a sequencer to start. What it acquired before is kept until `delete_acquisition_data`.
    static func qbloxArmSequencer(cluster: QbloxCluster?, slot: UInt32, sequencer: UInt32) throws {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        try check(qrace_control_qblox_arm_sequencer(clusterNative, slotNative, sequencerNative))
    }

    /// Empties the cluster's error queue. Fails with `QRACE_CONTROL_INSTRUMENT_ERROR` if it held anything.
    static func qbloxCheckErrorQueue(cluster: QbloxCluster?) throws {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        try check(qrace_control_qblox_check_error_queue(clusterNative))
    }

    /// Compiles a timed schedule for the Qblox clusters of a hardware configuration.
    ///
    /// On success `*compiled` is a handle to free with `qrace_control_compiled_instructions_free`; on failure it
    /// is null. `qrace_control_compiled_instructions_get_cluster` gives the instructions of each cluster.
    static func qbloxCompile(schedule: TimedSchedule?, hardware: HardwareConfig?) throws -> CompiledInstructions {
        defer { withExtendedLifetime(schedule) {} }
        defer { withExtendedLifetime(hardware) {} }
        let scheduleNative = schedule?.pointer
        let hardwareNative = hardware?.pointer
        var compiledNative: OpaquePointer?
        try check(qrace_control_qblox_compile(scheduleNative, hardwareNative, &compiledNative))
        return CompiledInstructions(compiledNative)
    }

    /// Connects to the cluster at `address`: a host, or a `host:port` (the port defaults to 5025).
    ///
    /// `timeout_ms` bounds the connection attempt and every later exchange with the cluster.
    /// On success `*cluster` is a handle to close with `qrace_control_qblox_close`; on failure it is null.
    static func qbloxConnect(address: String?, timeoutMs: UInt32) throws -> QbloxCluster {
        let arena = Arena()
        defer { arena.free() }
        let addressNative = try arena.copyText(address)
        let timeoutMsNative = timeoutMs
        var clusterNative: OpaquePointer?
        try check(qrace_control_qblox_connect(addressNative, timeoutMsNative, &clusterNative))
        return QbloxCluster(clusterNative)
    }

    /// Clears what a sequencer acquired, keeping its acquisitions.
    static func qbloxDeleteAcquisitionData(cluster: QbloxCluster?, slot: UInt32, sequencer: UInt32) throws {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        try check(qrace_control_qblox_delete_acquisition_data(clusterNative, slotNative, sequencerNative))
    }

    /// Writes to `*channels` the inputs a sequencer's acquisition paths are connected to, as
    /// `qrace_control_qblox_get_channel_map` does for outputs. Readout modules only.
    static func qbloxGetAcquisitionChannelMap(
        cluster: QbloxCluster?,
        slot: UInt32,
        sequencer: UInt32
    ) throws -> Channels {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        var channelsNative: OpaquePointer?
        try check(qrace_control_qblox_get_acquisition_channel_map(clusterNative, slotNative, sequencerNative, &channelsNative))
        return Channels(channelsNative)
    }

    /// Writes to `*acquisitions` a handle of everything a sequencer acquired, by acquisition name,
    /// which `qrace_control_acquisitions_get_count` and `qrace_control_acquisitions_get` read as arrays. Free it with
    /// `qrace_control_acquisitions_free`; on failure it is null.
    static func qbloxGetAcquisitions(cluster: QbloxCluster?, slot: UInt32, sequencer: UInt32) throws -> Acquisitions {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        var acquisitionsNative: OpaquePointer?
        try check(qrace_control_qblox_get_acquisitions(clusterNative, slotNative, sequencerNative, &acquisitionsNative))
        return Acquisitions(acquisitionsNative)
    }

    /// Writes to `*channels` a handle of the outputs a sequencer's paths are connected to, which
    /// `qrace_control_channels_get` reads. Free it with `qrace_control_channels_free`; on failure it is null.
    static func qbloxGetChannelMap(cluster: QbloxCluster?, slot: UInt32, sequencer: UInt32) throws -> Channels {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        var channelsNative: OpaquePointer?
        try check(qrace_control_qblox_get_channel_map(clusterNative, slotNative, sequencerNative, &channelsNative))
        return Channels(channelsNative)
    }

    /// Writes to `*identity` what the cluster said it is when it was connected to. Its strings are
    /// valid until the cluster is closed.
    static func qbloxGetIdentity(cluster: QbloxCluster?) throws -> Identity {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        var identityNative = CQraceControl.QraceControlIdentity()
        try check(qrace_control_qblox_get_identity(clusterNative, &identityNative))
        return Identity.read(identityNative)
    }

    /// Writes to `*json` the configuration of a channel of a QTM. Free it with `qrace_control_free_string`.
    /// Fails with `QRACE_CONTROL_INVALID_INPUT` on a module that is not a QTM.
    static func qbloxGetIoChannelConfig(cluster: QbloxCluster?, slot: UInt32, channel: UInt32) throws -> String? {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let channelNative = channel
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_qblox_get_io_channel_config(clusterNative, slotNative, channelNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Writes to `*json` what the scope of a channel of a QTM recorded since it was last read: a
    /// JSON list of its level each nanosecond, or of `[kind, time]` for each event, as the
    /// channel's `scope_mode` says. Free it with `qrace_control_free_string`.
    static func qbloxGetIoChannelScopeData(cluster: QbloxCluster?, slot: UInt32, channel: UInt32) throws -> String? {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let channelNative = channel
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_qblox_get_io_channel_scope_data(clusterNative, slotNative, channelNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Writes to `*module` the module at `index`, from 0, in the order of the slots. Its strings are
    /// valid until the cluster is closed.
    static func qbloxGetModule(cluster: QbloxCluster?, index: Int) throws -> Module {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let indexNative = index
        var moduleNative = CQraceControl.QraceControlModule()
        try check(qrace_control_qblox_get_module(clusterNative, indexNative, &moduleNative))
        return Module.read(moduleNative)
    }

    /// Writes to `*count` how many modules were in the cluster when it was connected to.
    static func qbloxGetModuleCount(cluster: QbloxCluster?) throws -> Int {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        var countNative = Int()
        try check(qrace_control_qblox_get_module_count(clusterNative, &countNative))
        return countNative
    }

    /// Writes a setting of a module to `*value`. The parameters are those of
    /// `qrace_control_qblox_set_module_parameter`.
    static func qbloxGetModuleParameter(
        cluster: QbloxCluster?,
        slot: UInt32,
        parameter: ModuleParameter,
        index: UInt32
    ) throws -> Double {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let parameterNative = parameter.native
        let indexNative = index
        var valueNative = Double()
        try check(qrace_control_qblox_get_module_parameter(clusterNative, slotNative, parameterNative, indexNative, &valueNative))
        return valueNative
    }

    /// Writes to `*results` a handle of what a run of the instructions measured, by acquisition
    /// label, which `qrace_control_results_get_count` and `qrace_control_results_get` read as arrays. Call it after
    /// `qrace_control_qblox_wait_done`. Free it with `qrace_control_results_free`; on failure it is null.
    static func qbloxGetResults(cluster: QbloxCluster?, instructions: ClusterInstructions?) throws -> Results {
        defer { withExtendedLifetime(cluster) {} }
        defer { withExtendedLifetime(instructions) {} }
        let clusterNative = cluster?.pointer
        let instructionsNative = instructions?.pointer
        var resultsNative: OpaquePointer?
        try check(qrace_control_qblox_get_results(clusterNative, instructionsNative, &resultsNative))
        return Results(resultsNative)
    }

    /// Writes to `*control` a handle to what stops the run of the cluster. Free it with
    /// `qrace_control_run_control_free`; on failure it is null.
    ///
    /// Ask for it before the run is waited for: the cluster is used by one thread at a time. The
    /// control is then used from another thread.
    static func qbloxGetRunControl(cluster: QbloxCluster?) throws -> RunControl {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        var controlNative: OpaquePointer?
        try check(qrace_control_qblox_get_run_control(clusterNative, &controlNative))
        return RunControl(controlNative)
    }

    /// Writes to `*json` the configuration of a readout module's scope, which records raw input.
    /// Free it with `qrace_control_free_string`. Fails with `QRACE_CONTROL_INVALID_INPUT` on a module that does not
    /// acquire.
    static func qbloxGetScopeConfig(cluster: QbloxCluster?, slot: UInt32) throws -> String? {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_qblox_get_scope_config(clusterNative, slotNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Writes the whole configuration of a sequencer to `*json`, as the cluster keeps it. Free it
    /// with `qrace_control_free_string`.
    static func qbloxGetSequencerConfig(cluster: QbloxCluster?, slot: UInt32, sequencer: UInt32) throws -> String? {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_qblox_get_sequencer_config(clusterNative, slotNative, sequencerNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Writes to `*report` a handle of a sequencer's status, state and flags, which
    /// `qrace_control_sequencer_report_get` reads. Free it with `qrace_control_sequencer_report_free`; on failure it is
    /// null.
    static func qbloxGetSequencerStatus(
        cluster: QbloxCluster?,
        slot: UInt32,
        sequencer: UInt32
    ) throws -> SequencerReport {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        var reportNative: OpaquePointer?
        try check(qrace_control_qblox_get_sequencer_status(clusterNative, slotNative, sequencerNative, &reportNative))
        return SequencerReport(reportNative)
    }

    /// Joins the bits of a register into one number for each repetition: bit `k` of the number is
    /// what `register[k]` was measured as.
    ///
    /// `results` are `count` acquisition labels and what they measured, as `qrace_control_results_get` writes
    /// them; arrays a kind of values does not use may be null. `register` is the name of a register of
    /// bits, or of one bit. On success `*numbers` is a handle, which `qrace_control_numbers_get` reads, to free
    /// with `qrace_control_numbers_free`; on failure it is null. A result whose enums are none of theirs, whose
    /// kind of values its protocol and bin mode do not have, or whose label is given twice is
    /// `QRACE_CONTROL_INVALID_INPUT`, as is what is not a bit of the register.
    static func qbloxJoinBits(results: [AcquisitionResult], register: String?) throws -> Numbers {
        let arena = Arena()
        defer { arena.free() }
        let resultsNative = arena.copyArray(try results.map { try $0.makeNative(arena) })
        let countNative = try getLength("count", [results.count])
        let registerNative = try arena.copyText(register)
        var numbersNative: OpaquePointer?
        try check(qrace_control_qblox_join_bits(resultsNative, countNative, registerNative, &numbersNative))
        return Numbers(numbersNative)
    }

    /// Sets the cluster up to run one cluster's instructions: its settings, and each sequencer's
    /// program, waveforms, weights and acquisitions.
    static func qbloxPrepare(cluster: QbloxCluster?, instructions: ClusterInstructions?) throws {
        defer { withExtendedLifetime(cluster) {} }
        defer { withExtendedLifetime(instructions) {} }
        let clusterNative = cluster?.pointer
        let instructionsNative = instructions?.pointer
        try check(qrace_control_qblox_prepare(clusterNative, instructionsNative))
    }

    /// Connects a sequencer's acquisition paths to the module's inputs. Readout modules only.
    static func qbloxSetAcquisitionChannelMap(
        cluster: QbloxCluster?,
        slot: UInt32,
        sequencer: UInt32,
        map: ChannelMap
    ) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        let mapNative = arena.copyOptional(try Optional(map).map { try $0.makeNative(arena) })
        try check(qrace_control_qblox_set_acquisition_channel_map(clusterNative, slotNative, sequencerNative, mapNative))
    }

    /// Connects a sequencer's paths to the module's outputs; a map of two empty lists disconnects it.
    static func qbloxSetChannelMap(cluster: QbloxCluster?, slot: UInt32, sequencer: UInt32, map: ChannelMap) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        let mapNative = arena.copyOptional(try Optional(map).map { try $0.makeNative(arena) })
        try check(qrace_control_qblox_set_channel_map(clusterNative, slotNative, sequencerNative, mapNative))
    }

    /// Sets a setting of a module that is one number. `index` says which output, input or oscillator
    /// of the module.
    static func qbloxSetModuleParameter(
        cluster: QbloxCluster?,
        slot: UInt32,
        parameter: ModuleParameter,
        index: UInt32,
        value: Double
    ) throws {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let parameterNative = parameter.native
        let indexNative = index
        let valueNative = value
        try check(qrace_control_qblox_set_module_parameter(clusterNative, slotNative, parameterNative, indexNative, valueNative))
    }

    /// Takes the 10 MHz reference from the cluster's own clock, or from its reference input.
    static func qbloxSetReferenceSource(cluster: QbloxCluster?, isInternal: Bool) throws {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let isInternalNative = isInternal
        try check(qrace_control_qblox_set_reference_source(clusterNative, isInternalNative))
    }

    /// Starts the sequencers of prepared instructions together: `qrace_control_qblox_arm`, then
    /// `qrace_control_qblox_start_all_sequencers`.
    static func qbloxStart(cluster: QbloxCluster?, instructions: ClusterInstructions?) throws {
        defer { withExtendedLifetime(cluster) {} }
        defer { withExtendedLifetime(instructions) {} }
        let clusterNative = cluster?.pointer
        let instructionsNative = instructions?.pointer
        try check(qrace_control_qblox_start(clusterNative, instructionsNative))
    }

    /// Starts every armed sequencer of every module together.
    static func qbloxStartAllSequencers(cluster: QbloxCluster?) throws {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        try check(qrace_control_qblox_start_all_sequencers(clusterNative))
    }

    /// Starts an armed sequencer.
    static func qbloxStartSequencer(cluster: QbloxCluster?, slot: UInt32, sequencer: UInt32) throws {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        try check(qrace_control_qblox_start_sequencer(clusterNative, slotNative, sequencerNative))
    }

    /// Stops every sequencer of every module, armed ones included.
    static func qbloxStopAllSequencers(cluster: QbloxCluster?) throws {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        try check(qrace_control_qblox_stop_all_sequencers(clusterNative))
    }

    /// Stops a sequencer.
    static func qbloxStopSequencer(cluster: QbloxCluster?, slot: UInt32, sequencer: UInt32) throws {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        try check(qrace_control_qblox_stop_sequencer(clusterNative, slotNative, sequencerNative))
    }

    /// Moves the trace the module's scope recorded into the acquisition `name` of a sequencer, where
    /// `qrace_control_qblox_get_acquisitions` finds it.
    static func qbloxStoreScopeAcquisition(
        cluster: QbloxCluster?,
        slot: UInt32,
        sequencer: UInt32,
        name: String?
    ) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        let nameNative = try arena.copyText(name)
        try check(qrace_control_qblox_store_scope_acquisition(clusterNative, slotNative, sequencerNative, nameNative))
    }

    /// Sets some values of the configuration of a channel of a QTM and leaves the rest as it is.
    /// `changes_json` is a JSON object from the name of a value, such as `out_mode`, to what to
    /// set it to. Fails with `QRACE_CONTROL_INVALID_INPUT` if the configuration has no such value.
    static func qbloxUpdateIoChannelConfig(
        cluster: QbloxCluster?,
        slot: UInt32,
        channel: UInt32,
        changesJson: String?
    ) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let channelNative = channel
        let changesJsonNative = try arena.copyText(changesJson)
        try check(qrace_control_qblox_update_io_channel_config(clusterNative, slotNative, channelNative, changesJsonNative))
    }

    /// Sets some values of a scope's configuration, as `qrace_control_qblox_update_sequencer_config` does
    /// for a sequencer.
    static func qbloxUpdateScopeConfig(cluster: QbloxCluster?, slot: UInt32, changesJson: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let changesJsonNative = try arena.copyText(changesJson)
        try check(qrace_control_qblox_update_scope_config(clusterNative, slotNative, changesJsonNative))
    }

    /// Sets some values of a sequencer's configuration and leaves the rest as it is.
    ///
    /// `changes_json` is an object: each key is a JSON pointer into the configuration, such as
    /// `/awg/0/nco/freq_hz`, and its value is what to put there. Fails with `QRACE_CONTROL_INVALID_INPUT` if
    /// the configuration has no such value.
    static func qbloxUpdateSequencerConfig(
        cluster: QbloxCluster?,
        slot: UInt32,
        sequencer: UInt32,
        changesJson: String?
    ) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        let changesJsonNative = try arena.copyText(changesJson)
        try check(qrace_control_qblox_update_sequencer_config(clusterNative, slotNative, sequencerNative, changesJsonNative))
    }

    /// Replaces the sequence of a sequencer.
    static func qbloxUploadSequence(
        cluster: QbloxCluster?,
        slot: UInt32,
        sequencer: UInt32,
        sequence: Sequence?
    ) throws {
        defer { withExtendedLifetime(cluster) {} }
        defer { withExtendedLifetime(sequence) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        let sequenceNative = sequence?.pointer
        try check(qrace_control_qblox_upload_sequence(clusterNative, slotNative, sequencerNative, sequenceNative))
    }

    /// Waits until every sequencer of the instructions has stopped. Fails with `QRACE_CONTROL_TIMEOUT`
    /// if one is still running after `timeout_ms`, with `QRACE_CONTROL_INSTRUMENT_ERROR` if one stopped on an
    /// error, and with `QRACE_CONTROL_STOPPED` if `qrace_control_run_control_stop` stopped the run.
    static func qbloxWaitDone(cluster: QbloxCluster?, instructions: ClusterInstructions?, timeoutMs: UInt32) throws {
        defer { withExtendedLifetime(cluster) {} }
        defer { withExtendedLifetime(instructions) {} }
        let clusterNative = cluster?.pointer
        let instructionsNative = instructions?.pointer
        let timeoutMsNative = timeoutMs
        try check(qrace_control_qblox_wait_done(clusterNative, instructionsNative, timeoutMsNative))
    }

    /// Waits until a sequencer is no longer running, then writes its status to `*report` as
    /// `qrace_control_qblox_get_sequencer_status` does. Fails with `QRACE_CONTROL_TIMEOUT` if it is still running after
    /// `timeout_ms`, and with `QRACE_CONTROL_STOPPED` if `qrace_control_run_control_stop` stopped the run.
    static func qbloxWaitForSequencer(
        cluster: QbloxCluster?,
        slot: UInt32,
        sequencer: UInt32,
        timeoutMs: UInt32
    ) throws -> SequencerReport {
        defer { withExtendedLifetime(cluster) {} }
        let clusterNative = cluster?.pointer
        let slotNative = slot
        let sequencerNative = sequencer
        let timeoutMsNative = timeoutMs
        var reportNative: OpaquePointer?
        try check(qrace_control_qblox_wait_for_sequencer(clusterNative, slotNative, sequencerNative, timeoutMsNative, &reportNative))
        return SequencerReport(reportNative)
    }

    /// Writes to `*is_ramping` whether a call that ramps is under way on the rack: a set of a DAC
    /// that has a ramp, or `qrace_control_spi_rack_set_dacs_zero`.
    static func rampControlIsRamping(control: RampControl?) throws -> Bool {
        defer { withExtendedLifetime(control) {} }
        let controlNative = control?.pointer
        var isRampingNative = Bool()
        try check(qrace_control_ramp_control_is_ramping(controlNative, &isRampingNative))
        return isRampingNative
    }

    /// Stops the ramp that is under way on the rack, if one is: its DAC stays at the step it is
    /// on, and the call that ramps returns `QRACE_CONTROL_STOPPED`. `qrace_control_spi_rack_set_dacs_zero` is stopped
    /// as a whole. Does nothing if no ramp is under way.
    static func rampControlStop(control: RampControl?) throws {
        defer { withExtendedLifetime(control) {} }
        let controlNative = control?.pointer
        try check(qrace_control_ramp_control_stop(controlNative))
    }

    /// Writes to `*result` what the acquisition label at `index`, from 0, measured; the labels are
    /// in their order as strings. Its pointers are valid until the results are freed.
    static func resultsGet(results: Results?, index: Int) throws -> AcquisitionResult {
        defer { withExtendedLifetime(results) {} }
        let resultsNative = results?.pointer
        let indexNative = index
        var resultNative = CQraceControl.QraceControlAcquisitionResult()
        try check(qrace_control_results_get(resultsNative, indexNative, &resultNative))
        return AcquisitionResult.read(resultNative)
    }

    /// Writes to `*count` how many acquisition labels the results hold.
    static func resultsGetCount(results: Results?) throws -> Int {
        defer { withExtendedLifetime(results) {} }
        let resultsNative = results?.pointer
        var countNative = Int()
        try check(qrace_control_results_get_count(resultsNative, &countNative))
        return countNative
    }

    /// Stops the run that was armed last: the call that waits for it stops every sequencer of the
    /// cluster and returns `QRACE_CONTROL_STOPPED`, and so does one that waits for it later. The next run is
    /// not stopped.
    static func runControlStop(control: RunControl?) throws {
        defer { withExtendedLifetime(control) {} }
        let controlNative = control?.pointer
        try check(qrace_control_run_control_stop(controlNative))
    }

    /// Adds an operation where `placement` says, or, if it is null, where the one before it ends.
    /// `constraints` are more places it may go. The operation is copied. The placement is checked
    /// here: a label another operation has is `QRACE_CONTROL_INVALID_INPUT`. That each label it is placed
    /// against is one an operation has is checked when the schedule is built.
    static func scheduleBuilderAdd(
        builder: ScheduleBuilder?,
        operation: Operation?,
        placement: Placement?,
        constraints: [TimingConstraint]
    ) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(builder) {} }
        defer { withExtendedLifetime(operation) {} }
        let builderNative = builder?.pointer
        let operationNative = operation?.pointer
        let placementNative = arena.copyOptional(try placement.map { try $0.makeNative(arena) })
        let constraintsNative = arena.copyArray(try constraints.map { try $0.makeNative(arena) })
        let constraintCountNative = try getLength("constraint_count", [constraints.count])
        try check(qrace_control_schedule_builder_add(builderNative, operationNative, placementNative, constraintsNative, constraintCountNative))
    }

    /// Writes to `*schedule` the schedule of the operations added so far, checked. The builder is
    /// left as it is, to add to and build again.
    ///
    /// On success `*schedule` is a handle to free with `qrace_control_schedule_free`; on failure it is null.
    static func scheduleBuilderBuild(builder: ScheduleBuilder?) throws -> Schedule {
        defer { withExtendedLifetime(builder) {} }
        let builderNative = builder?.pointer
        var scheduleNative: OpaquePointer?
        try check(qrace_control_schedule_builder_build(builderNative, &scheduleNative))
        return Schedule(scheduleNative)
    }

    /// Starts a schedule called `name`, which may be null for none, run `repetitions` times.
    ///
    /// On success `*builder` is a handle to free with `qrace_control_schedule_builder_free`; on failure it is
    /// null.
    static func scheduleBuilderNew(name: String?, repetitions: UInt32) throws -> ScheduleBuilder {
        let arena = Arena()
        defer { arena.free() }
        let nameNative = try arena.copyText(name)
        let repetitionsNative = repetitions
        var builderNative: OpaquePointer?
        try check(qrace_control_schedule_builder_new(nameNative, repetitionsNative, &builderNative))
        return ScheduleBuilder(builderNative)
    }

    /// Gives a clock the frequency the schedule runs it at, in hertz, in place of the device
    /// configuration's.
    static func scheduleBuilderSetClock(builder: ScheduleBuilder?, clock: String?, frequency: Double) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(builder) {} }
        let builderNative = builder?.pointer
        let clockNative = try arena.copyText(clock)
        let frequencyNative = frequency
        try check(qrace_control_schedule_builder_set_clock(builderNative, clockNative, frequencyNative))
    }

    /// Gives the schedule a length, in seconds: its operations end within it, and what follows it
    /// waits for all of it.
    static func scheduleBuilderSetDuration(builder: ScheduleBuilder?, duration: Double) throws {
        defer { withExtendedLifetime(builder) {} }
        let builderNative = builder?.pointer
        let durationNative = duration
        try check(qrace_control_schedule_builder_set_duration(builderNative, durationNative))
    }

    /// Reads a schedule of gates and pulse-level operations from JSON: `name`, `repetitions`,
    /// `clocks` and `operations`. Free it with `qrace_control_schedule_free`.
    static func scheduleRead(text: String?, format: Format) throws -> Schedule {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var scheduleNative: OpaquePointer?
        try check(qrace_control_schedule_read(textNative, formatNative, &scheduleNative))
        return Schedule(scheduleNative)
    }

    /// Writes a schedule to `*json`. Free it with `qrace_control_free_string`.
    static func scheduleToJson(schedule: Schedule?) throws -> String? {
        defer { withExtendedLifetime(schedule) {} }
        let scheduleNative = schedule?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_schedule_to_json(scheduleNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Makes a copy of a schedule that is run `repetitions` times, at least once. On success
    /// `*repeated` is a handle to free with `qrace_control_schedule_free`; on failure it is null.
    static func scheduleWithRepetitions(schedule: Schedule?, repetitions: UInt32) throws -> Schedule {
        defer { withExtendedLifetime(schedule) {} }
        let scheduleNative = schedule?.pointer
        let repetitionsNative = repetitions
        var repeatedNative: OpaquePointer?
        try check(qrace_control_schedule_with_repetitions(scheduleNative, repetitionsNative, &repeatedNative))
        return Schedule(repeatedNative)
    }

    /// Makes a sequence of a Q1ASM program, its waveforms, its weights and its acquisitions, which
    /// `qrace_control_qblox_upload_sequence` takes. All of them are copied. An array with a count of 0 may be
    /// null.
    ///
    /// On success `*sequence` is a handle to free with `qrace_control_sequence_free`; on failure it is null. A
    /// program that is not ASCII or too long, a name a cluster cannot hold or that is given twice, and
    /// a sample outside -1 to 1 are `QRACE_CONTROL_INVALID_INPUT`.
    static func sequenceNew(
        program: String?,
        waveforms: [Waveform],
        weights: [Waveform],
        acquisitions: [AcquisitionSpec]
    ) throws -> Sequence {
        let arena = Arena()
        defer { arena.free() }
        let programNative = try arena.copyText(program)
        let waveformsNative = arena.copyArray(try waveforms.map { try $0.makeNative(arena) })
        let waveformCountNative = try getLength("waveform_count", [waveforms.count])
        let weightsNative = arena.copyArray(try weights.map { try $0.makeNative(arena) })
        let weightCountNative = try getLength("weight_count", [weights.count])
        let acquisitionsNative = arena.copyArray(try acquisitions.map { try $0.makeNative(arena) })
        let acquisitionCountNative = try getLength("acquisition_count", [acquisitions.count])
        var sequenceNative: OpaquePointer?
        try check(qrace_control_sequence_new(programNative, waveformsNative, waveformCountNative, weightsNative, weightCountNative, acquisitionsNative, acquisitionCountNative, &sequenceNative))
        return Sequence(sequenceNative)
    }

    /// Reads what a sequencer runs from JSON, in the layout of qblox-instruments' sequence files:
    /// `program`, and `waveforms`, `weights` and `acquisitions` by name, each of which may be left
    /// out; one that is `null` counts as left out. It is checked as `qrace_control_sequence_new` checks it. An attribute a sequence lacks, a name that
    /// is given twice and a list where an object belongs are refused. Free it with
    /// `qrace_control_sequence_free`.
    static func sequenceRead(text: String?, format: Format) throws -> Sequence {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var sequenceNative: OpaquePointer?
        try check(qrace_control_sequence_read(textNative, formatNative, &sequenceNative))
        return Sequence(sequenceNative)
    }

    /// Writes to `*status` the status a report holds. Its pointers are valid until the report is
    /// freed.
    static func sequencerReportGet(report: SequencerReport?) throws -> SequencerStatus {
        defer { withExtendedLifetime(report) {} }
        let reportNative = report?.pointer
        var statusNative = CQraceControl.QraceControlSequencerStatus()
        try check(qrace_control_sequencer_report_get(reportNative, &statusNative))
        return SequencerStatus.read(statusNative)
    }

    /// Adds the couplers of an SPI configuration, to set the current of each by its name: the S4g that
    /// each is on, unless it was added before, and the ramp of its DAC. Nothing that the rack outputs
    /// changes. `spi_config` is the text of an `spi_config.toml`, which qrace-tuner reads too.
    static func spiRackAddCouplers(rack: SpiRack?, spiConfig: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let spiConfigNative = try arena.copyText(spiConfig)
        try check(qrace_control_spi_rack_add_couplers(rackNative, spiConfigNative))
    }

    /// Says that the module at `address`, 1 to 15, is of `module_type`, and reads its DACs.
    /// Nothing they output changes. A module is added before its DACs are used.
    static func spiRackAddSpiModule(rack: SpiRack?, address: UInt8, moduleType: SpiModuleType) throws {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let addressNative = address
        let moduleTypeNative = moduleType.native
        try check(qrace_control_spi_rack_add_spi_module(rackNative, addressNative, moduleTypeNative))
    }

    /// Makes a DAC go to each new value at once, which is how a DAC starts.
    static func spiRackClearRamp(rack: SpiRack?, module: UInt8, dac: UInt8) throws {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let moduleNative = module
        let dacNative = dac
        try check(qrace_control_spi_rack_clear_ramp(rackNative, moduleNative, dacNative))
    }

    /// Opens the serial port of an SPI rack's controller, such as `/dev/ttyACM0` or `COM4`, and
    /// unlocks the rack. A port that starts with `socket://`, as `socket://127.0.0.1:5026` does, is
    /// the TCP socket of an emulated rack.
    ///
    /// `timeout_ms` is how long the rack has to answer anything asked of it. On success `*rack` is a
    /// handle to close with `qrace_control_spi_rack_close`; on failure it is null.
    static func spiRackConnect(port: String?, timeoutMs: UInt32) throws -> SpiRack {
        let arena = Arena()
        defer { arena.free() }
        let portNative = try arena.copyText(port)
        let timeoutMsNative = timeoutMs
        var rackNative: OpaquePointer?
        try check(qrace_control_spi_rack_connect(portNative, timeoutMsNative, &rackNative))
        return SpiRack(rackNative)
    }

    /// Writes the positive and the negative battery voltage, in volts, to `*positive` and
    /// `*negative`.
    static func spiRackGetBatteryVoltages(rack: SpiRack?) throws -> (positive: Double, negative: Double) {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        var positiveNative = Double()
        var negativeNative = Double()
        try check(qrace_control_spi_rack_get_battery_voltages(rackNative, &positiveNative, &negativeNative))
        return (positiveNative, negativeNative)
    }

    /// Writes the current, in amperes, that biases a coupler to `*current`.
    static func spiRackGetCouplerCurrent(rack: SpiRack?, coupler: String?) throws -> Double {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let couplerNative = try arena.copyText(coupler)
        var currentNative = Double()
        try check(qrace_control_spi_rack_get_coupler_current(rackNative, couplerNative, &currentNative))
        return currentNative
    }

    /// Writes the current, in amperes, that a DAC of an S4g outputs to `*current`.
    static func spiRackGetCurrent(rack: SpiRack?, module: UInt8, dac: UInt8) throws -> Double {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let moduleNative = module
        let dacNative = dac
        var currentNative = Double()
        try check(qrace_control_spi_rack_get_current(rackNative, moduleNative, dacNative, &currentNative))
        return currentNative
    }

    /// Writes the firmware version of the controller to `*text`, as plain text. Free it with
    /// `qrace_control_free_string`.
    static func spiRackGetFirmwareVersion(rack: SpiRack?) throws -> String? {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        var textNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_spi_rack_get_firmware_version(rackNative, &textNative))
        return takeText(textNative)
    }

    /// Writes the modules that were added to `*modules`.
    static func spiRackGetModules(rack: SpiRack?) throws -> SpiModules {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        var modulesNative = CQraceControl.QraceControlSpiModules()
        try check(qrace_control_spi_rack_get_modules(rackNative, &modulesNative))
        return SpiModules.read(modulesNative)
    }

    /// Writes the ramp of a DAC to `*rate` and `*max_step`; both are 0 for a DAC with no ramp.
    static func spiRackGetRamp(rack: SpiRack?, module: UInt8, dac: UInt8) throws -> (rate: Double, maxStep: Double) {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let moduleNative = module
        let dacNative = dac
        var rateNative = Double()
        var maxStepNative = Double()
        try check(qrace_control_spi_rack_get_ramp(rackNative, moduleNative, dacNative, &rateNative, &maxStepNative))
        return (rateNative, maxStepNative)
    }

    /// Writes a handle to what stops the ramps of a rack to `*control`. Free it with
    /// `qrace_control_ramp_control_free`; on failure it is null.
    ///
    /// Ask for it before a ramp starts: the rack is used by one thread at a time, and a ramp
    /// holds it until it is done. The control is then used from another thread.
    static func spiRackGetRampControl(rack: SpiRack?) throws -> RampControl {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        var controlNative: OpaquePointer?
        try check(qrace_control_spi_rack_get_ramp_control(rackNative, &controlNative))
        return RampControl(controlNative)
    }

    /// Writes the span of a DAC to `*span`.
    static func spiRackGetSpan(rack: SpiRack?, module: UInt8, dac: UInt8) throws -> Span {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let moduleNative = module
        let dacNative = dac
        var spanNative = CQraceControl.QraceControlSpan(rawValue: 0)
        try check(qrace_control_spi_rack_get_span(rackNative, moduleNative, dacNative, &spanNative))
        return Span.read(spanNative)
    }

    /// Writes the smallest change a DAC makes in its span, in amperes or volts, to `*stepsize`.
    static func spiRackGetStepsize(rack: SpiRack?, module: UInt8, dac: UInt8) throws -> Double {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let moduleNative = module
        let dacNative = dac
        var stepsizeNative = Double()
        try check(qrace_control_spi_rack_get_stepsize(rackNative, moduleNative, dacNative, &stepsizeNative))
        return stepsizeNative
    }

    /// Writes the temperature of the controller, in degrees Celsius, to `*temperature`.
    static func spiRackGetTemperature(rack: SpiRack?) throws -> Double {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        var temperatureNative = Double()
        try check(qrace_control_spi_rack_get_temperature(rackNative, &temperatureNative))
        return temperatureNative
    }

    /// Writes the voltage, in volts, that a DAC of a D5a outputs to `*voltage`.
    static func spiRackGetVoltage(rack: SpiRack?, module: UInt8, dac: UInt8) throws -> Double {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let moduleNative = module
        let dacNative = dac
        var voltageNative = Double()
        try check(qrace_control_spi_rack_get_voltage(rackNative, moduleNative, dacNative, &voltageNative))
        return voltageNative
    }

    /// Sets the current, in amperes, that biases a coupler. It must be within the coupler's
    /// `max_current`, either way. This returns when the coupler's ramp is done.
    static func spiRackSetCouplerCurrent(rack: SpiRack?, coupler: String?, current: Double) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let couplerNative = try arena.copyText(coupler)
        let currentNative = current
        try check(qrace_control_spi_rack_set_coupler_current(rackNative, couplerNative, currentNative))
    }

    /// Sets the current, in amperes, that DAC `dac` of the S4g at address `module` outputs. It
    /// must be within the span of the DAC. If the DAC has a ramp, this returns when the ramp is
    /// done.
    static func spiRackSetCurrent(rack: SpiRack?, module: UInt8, dac: UInt8, current: Double) throws {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let moduleNative = module
        let dacNative = dac
        let currentNative = current
        try check(qrace_control_spi_rack_set_current(rackNative, moduleNative, dacNative, currentNative))
    }

    /// Sets every DAC of every module that was added to 0, each by its ramp if it has one.
    static func spiRackSetDacsZero(rack: SpiRack?) throws {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        try check(qrace_control_spi_rack_set_dacs_zero(rackNative))
    }

    /// Makes a DAC go to each new value in steps of at most `max_step`, in amperes or volts, at
    /// `rate`, in amperes or volts a second. Both are above 0. A rate that takes more than a day
    /// to cross the widest span of the module is taken for a mistake, and refused.
    static func spiRackSetRamp(rack: SpiRack?, module: UInt8, dac: UInt8, rate: Double, maxStep: Double) throws {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let moduleNative = module
        let dacNative = dac
        let rateNative = rate
        let maxStepNative = maxStep
        try check(qrace_control_spi_rack_set_ramp(rackNative, moduleNative, dacNative, rateNative, maxStepNative))
    }

    /// Changes the span of a DAC to `span`, keeping what it outputs. Fails if the span does not
    /// hold that.
    static func spiRackSetSpan(rack: SpiRack?, module: UInt8, dac: UInt8, span: Span) throws {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let moduleNative = module
        let dacNative = dac
        let spanNative = span.native
        try check(qrace_control_spi_rack_set_span(rackNative, moduleNative, dacNative, spanNative))
    }

    /// Sets the voltage, in volts, that DAC `dac` of the D5a at address `module` outputs. It must
    /// be within the span of the DAC. If the DAC has a ramp, this returns when the ramp is done.
    static func spiRackSetVoltage(rack: SpiRack?, module: UInt8, dac: UInt8, voltage: Double) throws {
        defer { withExtendedLifetime(rack) {} }
        let rackNative = rack?.pointer
        let moduleNative = module
        let dacNative = dac
        let voltageNative = voltage
        try check(qrace_control_spi_rack_set_voltage(rackNative, moduleNative, dacNative, voltageNative))
    }

    /// Reads a timed schedule from JSON. Free it with `qrace_control_timed_schedule_free`.
    static func timedScheduleRead(text: String?, format: Format) throws -> TimedSchedule {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var scheduleNative: OpaquePointer?
        try check(qrace_control_timed_schedule_read(textNative, formatNative, &scheduleNative))
        return TimedSchedule(scheduleNative)
    }

    /// Writes a timed schedule to `*json`. Free it with `qrace_control_free_string`.
    static func timedScheduleToJson(schedule: TimedSchedule?) throws -> String? {
        defer { withExtendedLifetime(schedule) {} }
        let scheduleNative = schedule?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_control_timed_schedule_to_json(scheduleNative, &jsonNative))
        return takeText(jsonNative)
    }

}
