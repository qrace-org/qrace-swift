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



/// An operation of a schedule: a gate, a pulse-level operation or control flow, which a ``ScheduleBuilder`` places.
///
/// Each is checked as it is made. Durations are in seconds, angles and phases in degrees, frequencies in hertz, and
/// amplitudes fractions of the output's full scale. A `clock` left out is that of the operation. `deviceOverrides`
/// replace values of the device configuration for one gate, as `["amp180": 0.2]`.
public struct ScheduleOperation: @unchecked Sendable {
    // Nothing changes it once it is made.
    let handle: QraceControlLayer.Operation

    init(_ handle: QraceControlLayer.Operation) {
        self.handle = handle
    }

    public static func x(qubit: String, deviceOverrides: [String: JSONValue] = [:]) throws -> ScheduleOperation {
        try gate(.x, [qubit], deviceOverrides)
    }

    public static func y(qubit: String, deviceOverrides: [String: JSONValue] = [:]) throws -> ScheduleOperation {
        try gate(.y, [qubit], deviceOverrides)
    }

    public static func x90(qubit: String, deviceOverrides: [String: JSONValue] = [:]) throws -> ScheduleOperation {
        try gate(.x90, [qubit], deviceOverrides)
    }

    public static func y90(qubit: String, deviceOverrides: [String: JSONValue] = [:]) throws -> ScheduleOperation {
        try gate(.y90, [qubit], deviceOverrides)
    }

    public static func z(qubit: String, deviceOverrides: [String: JSONValue] = [:]) throws -> ScheduleOperation {
        try gate(.z, [qubit], deviceOverrides)
    }

    public static func z90(qubit: String, deviceOverrides: [String: JSONValue] = [:]) throws -> ScheduleOperation {
        try gate(.z90, [qubit], deviceOverrides)
    }

    public static func s(qubit: String, deviceOverrides: [String: JSONValue] = [:]) throws -> ScheduleOperation {
        try gate(.s, [qubit], deviceOverrides)
    }

    public static func sDagger(
        qubit: String,
        deviceOverrides: [String: JSONValue] = [:]
    ) throws -> ScheduleOperation {
        try gate(.sDagger, [qubit], deviceOverrides)
    }

    public static func t(qubit: String, deviceOverrides: [String: JSONValue] = [:]) throws -> ScheduleOperation {
        try gate(.t, [qubit], deviceOverrides)
    }

    public static func tDagger(
        qubit: String,
        deviceOverrides: [String: JSONValue] = [:]
    ) throws -> ScheduleOperation {
        try gate(.tDagger, [qubit], deviceOverrides)
    }

    public static func h(
        qubits: [String],
        deviceOverrides: [String: JSONValue] = [:]
    ) throws -> ScheduleOperation {
        try gate(.h, qubits, deviceOverrides)
    }

    public static func reset(
        qubits: [String],
        deviceOverrides: [String: JSONValue] = [:]
    ) throws -> ScheduleOperation {
        try gate(.reset, qubits, deviceOverrides)
    }

    public static func cz(
        control: String,
        target: String,
        deviceOverrides: [String: JSONValue] = [:]
    ) throws -> ScheduleOperation {
        try gate(.cz, [control, target], deviceOverrides)
    }

    public static func cnot(
        control: String,
        target: String,
        deviceOverrides: [String: JSONValue] = [:]
    ) throws -> ScheduleOperation {
        try gate(.cnot, [control, target], deviceOverrides)
    }

    public static func rxy(
        theta: Double,
        phi: Double,
        qubit: String,
        deviceOverrides: [String: JSONValue] = [:]
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationRxy(
            theta: theta,
            phi: phi,
            qubit: qubit,
            overrides: makeOverrides(deviceOverrides)))
    }

    public static func rz(
        theta: Double,
        qubit: String,
        deviceOverrides: [String: JSONValue] = [:]
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationRz(
            theta: theta,
            qubit: qubit,
            overrides: makeOverrides(deviceOverrides)))
    }

    public static func measure(
        qubits: [String],
        acqLabel: String? = nil,
        acqProtocol: String? = nil,
        averageSegmentRepetitions: Bool = true,
        feedbackTriggerLabel: String? = nil,
        deviceOverrides: [String: JSONValue] = [:]
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationMeasure(
            qubits: qubits,
            acqLabel: acqLabel,
            acqProtocol: acqProtocol,
            averageSegmentRepetitions: averageSegmentRepetitions,
            feedbackTriggerLabel: feedbackTriggerLabel,
            overrides: makeOverrides(deviceOverrides)))
    }

    public static func conditionalReset(
        qubit: String,
        acqLabel: String? = nil,
        averageSegmentRepetitions: Bool = true
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationConditionalReset(
            qubit: qubit,
            acqLabel: acqLabel,
            averageSegmentRepetitions: averageSegmentRepetitions))
    }

    public static func idlePulse(duration: Double) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationIdlePulse(duration: duration))
    }

    /// `amplitude` is that of the I path, and `amplitudeQ` that of the Q path.
    public static func squarePulse(
        amplitude: Double,
        amplitudeQ: Double = 0,
        duration: Double,
        port: String,
        clock: String? = nil,
        phase: Double = 0
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationSquarePulse(
            amplitude: QraceControlLayer.Complex(re: amplitude, im: amplitudeQ),
            duration: duration,
            port: port,
            clock: clock,
            phase: phase))
    }

    public static func dragPulse(
        amplitude: Double,
        beta: Double,
        duration: Double,
        port: String,
        clock: String,
        sigma: Double? = nil,
        phase: Double = 0
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationDragPulse(
            amplitude: amplitude,
            beta: beta,
            duration: duration,
            port: port,
            clock: clock,
            sigma: sigma,
            phase: phase))
    }

    public static func gaussPulse(
        amplitude: Double,
        duration: Double,
        port: String,
        clock: String? = nil,
        sigma: Double? = nil,
        phase: Double = 0
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationGaussPulse(
            amplitude: amplitude,
            duration: duration,
            port: port,
            clock: clock,
            sigma: sigma,
            phase: phase))
    }

    public static func rampPulse(
        amplitude: Double,
        duration: Double,
        port: String,
        clock: String? = nil,
        phase: Double = 0
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationRampPulse(
            amplitude: amplitude,
            duration: duration,
            port: port,
            clock: clock,
            phase: phase))
    }

    public static func softSquarePulse(
        amplitude: Double,
        duration: Double,
        port: String,
        clock: String? = nil,
        phase: Double = 0
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationSoftSquarePulse(
            amplitude: amplitude,
            duration: duration,
            port: port,
            clock: clock,
            phase: phase))
    }

    public static func numericalPulse(
        samples: [IQPoint],
        tSamples: [Double],
        port: String,
        clock: String? = nil,
        amplitude: IQPoint = IQPoint(i: 1, q: 0),
        interpolation: Interpolation = .linear,
        phase: Double = 0
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationNumericalPulse(
            samples: samples.map { QraceControlLayer.Complex(re: $0.i, im: $0.q) },
            tSamples: tSamples,
            port: port,
            clock: clock,
            amplitude: QraceControlLayer.Complex(re: amplitude.i, im: amplitude.q),
            interpolation: UInt32(interpolation.rawValue),
            phase: phase))
    }

    public static func voltageOffset(
        offsetPathI: Double,
        offsetPathQ: Double,
        port: String,
        clock: String? = nil
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationVoltageOffset(
            offsetPathI: offsetPathI,
            offsetPathQ: offsetPathQ,
            port: port,
            clock: clock))
    }

    public static func shiftClockPhase(phaseShift: Double, clock: String) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationShiftClockPhase(phaseShift: phaseShift, clock: clock))
    }

    public static func setClockPhase(phase: Double, clock: String) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationSetClockPhase(phase: phase, clock: clock))
    }

    public static func resetClockPhase(clock: String) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationResetClockPhase(clock: clock))
    }

    public static func setClockFrequency(clock: String, frequency: Double? = nil) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationSetClockFrequency(clock: clock, frequency: frequency))
    }

    public static func readClockPhase(clock: String, reading: String) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationReadClockPhase(clock: clock, reading: reading))
    }

    public static func shiftClockPhaseByReadings(
        clock: String,
        phaseShift: Double,
        readings: [String: Double]
    ) throws -> ScheduleOperation {
        let (names, factors) = split(readings)
        return try ScheduleOperation(QraceControlLayer.operationShiftClockPhaseByReadings(
            phaseShift: phaseShift,
            clock: clock,
            names: names,
            factors: factors))
    }

    public static func setClockPhaseByReadings(
        clock: String,
        phase: Double,
        readings: [String: Double]
    ) throws -> ScheduleOperation {
        let (names, factors) = split(readings)
        return try ScheduleOperation(QraceControlLayer.operationSetClockPhaseByReadings(
            phase: phase,
            clock: clock,
            names: names,
            factors: factors))
    }

    public static func stretchDelay(duration: Double, stretches: [String: Double]) throws -> ScheduleOperation {
        let (names, factors) = split(stretches)
        return try ScheduleOperation(QraceControlLayer.operationStretchDelay(
            duration: duration,
            names: names,
            factors: factors))
    }

    public static func synchronize() throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationSynchronize())
    }

    public static func iqIntegration(
        port: String,
        clock: String,
        acqLabel: String,
        duration: Double? = nil,
        weightsA: [Double] = [],
        weightsB: [Double] = [],
        averageSegmentRepetitions: Bool = true
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationIqIntegration(
            port: port,
            clock: clock,
            duration: duration,
            acqLabel: acqLabel,
            weightsA: weightsA,
            weightsB: weightsB,
            averageSegmentRepetitions: averageSegmentRepetitions))
    }

    public static func thresholdedIqIntegration(
        port: String,
        clock: String,
        duration: Double,
        acqLabel: String,
        acqRotation: Double = 0,
        acqThreshold: Double = 0,
        averageSegmentRepetitions: Bool = true,
        feedbackTriggerLabel: String? = nil
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationThresholdedIqIntegration(
            port: port,
            clock: clock,
            duration: duration,
            acqLabel: acqLabel,
            acqRotation: acqRotation,
            acqThreshold: acqThreshold,
            averageSegmentRepetitions: averageSegmentRepetitions,
            feedbackTriggerLabel: feedbackTriggerLabel))
    }

    public static func trace(
        port: String,
        clock: String,
        duration: Double,
        acqLabel: String
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationTrace(
            duration: duration,
            port: port,
            clock: clock,
            acqLabel: acqLabel))
    }

    public static func triggerCount(
        port: String,
        clock: String,
        duration: Double,
        acqLabel: String,
        averageSegmentRepetitions: Bool = true,
        fineStartDelay: Double = 0,
        fineEndDelay: Double = 0
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationTriggerCount(
            port: port,
            clock: clock,
            duration: duration,
            acqLabel: acqLabel,
            averageSegmentRepetitions: averageSegmentRepetitions,
            fineStartDelay: fineStartDelay,
            fineEndDelay: fineEndDelay))
    }

    public static func triggerCountDistribution(
        port: String,
        clock: String,
        duration: Double,
        acqLabel: String,
        fineStartDelay: Double = 0,
        fineEndDelay: Double = 0
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationTriggerCountDistribution(
            port: port,
            clock: clock,
            duration: duration,
            acqLabel: acqLabel,
            fineStartDelay: fineStartDelay,
            fineEndDelay: fineEndDelay))
    }

    public static func thresholdedTriggerCount(
        port: String,
        clock: String,
        duration: Double,
        threshold: Int,
        acqLabel: String,
        feedbackTriggerCondition: TriggerCondition = .greaterThanEqualTo,
        averageSegmentRepetitions: Bool = true,
        feedbackTriggerLabel: String? = nil
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationThresholdedTriggerCount(
            port: port,
            clock: clock,
            duration: duration,
            threshold: Checks.checkCount(threshold, "threshold"),
            feedbackTriggerCondition: UInt32(feedbackTriggerCondition.rawValue),
            acqLabel: acqLabel,
            averageSegmentRepetitions: averageSegmentRepetitions,
            feedbackTriggerLabel: feedbackTriggerLabel))
    }

    public static func timetag(
        duration: Double,
        port: String,
        acqLabel: String,
        clock: String? = nil,
        averageSegmentRepetitions: Bool = true,
        timeSource: TimeSource = .first,
        timeRef: TimeRef = .start,
        timeRefPort: String? = nil,
        fineStartDelay: Double = 0,
        fineEndDelay: Double = 0
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationTimetag(
            duration: duration,
            port: port,
            clock: clock,
            acqLabel: acqLabel,
            averageSegmentRepetitions: averageSegmentRepetitions,
            timeSource: UInt32(timeSource.rawValue),
            timeRef: UInt32(timeRef.rawValue),
            timeRefPort: timeRefPort,
            fineStartDelay: fineStartDelay,
            fineEndDelay: fineEndDelay))
    }

    public static func timetagTrace(
        duration: Double,
        port: String,
        acqLabel: String,
        clock: String? = nil,
        timeRef: TimeRef = .start,
        timeRefPort: String? = nil,
        fineStartDelay: Double = 0,
        fineEndDelay: Double = 0
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationTimetagTrace(
            duration: duration,
            port: port,
            clock: clock,
            acqLabel: acqLabel,
            timeRef: UInt32(timeRef.rawValue),
            timeRefPort: timeRefPort,
            fineStartDelay: fineStartDelay,
            fineEndDelay: fineEndDelay))
    }

    public static func markerPulse(
        duration: Double,
        port: String,
        clock: String? = nil,
        fineStartDelay: Double = 0,
        fineEndDelay: Double = 0
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationMarkerPulse(
            duration: duration,
            port: port,
            clock: clock,
            fineStartDelay: fineStartDelay,
            fineEndDelay: fineEndDelay))
    }

    public static func timestamp(port: String, clock: String? = nil) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationTimestamp(port: port, clock: clock))
    }

    /// `body` done `repetitions` times.
    public static func loop(
        body: ScheduleOperation,
        repetitions: Int,
        strategy: LoopStrategy? = nil
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationLoop(
            body: body.handle,
            repetitions: Checks.checkCount(repetitions, "repetitions"),
            strategy: UInt32(strategy?.rawValue ?? 0)))
    }

    /// A pulse whose amplitude goes up by `step` at each pass of the loop that holds it.
    public static func stepped(operation: ScheduleOperation, step: Double) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationStepped(operation: operation.handle, step: step))
    }

    /// `body` done if the trigger of the labels says so.
    public static func conditional(
        body: ScheduleOperation,
        feedbackTriggerLabel: String,
        otherFeedbackTriggerLabels: [String] = [],
        feedbackTriggerOperator: TriggerOperator = .or
    ) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationConditional(
            body: body.handle,
            labels: [feedbackTriggerLabel] + otherFeedbackTriggerLabels,
            operator_: UInt32(feedbackTriggerOperator.rawValue)))
    }

    /// A whole schedule done as one operation.
    public static func schedule(_ schedule: Schedule) throws -> ScheduleOperation {
        try ScheduleOperation(QraceControlLayer.operationSchedule(schedule: schedule.handle))
    }

    private static func gate(
        _ gate: QraceControlLayer.Gate,
        _ qubits: [String],
        _ deviceOverrides: [String: JSONValue]
    ) throws -> ScheduleOperation {
        let overrides = try makeOverrides(deviceOverrides)
        return try ScheduleOperation(QraceControlLayer.operationGate(gate: gate, qubits: qubits, overrides: overrides))
    }

    private static func split(_ factors: [String: Double]) -> ([String?], [Double]) {
        let sorted = factors.sorted { $0.key < $1.key }
        return (sorted.map(\.key), sorted.map(\.value))
    }

    private static func makeOverrides(
        _ deviceOverrides: [String: JSONValue]
    ) throws -> [QraceControlLayer.DeviceOverride] {
        try deviceOverrides.sorted { $0.key < $1.key }.map { name, value in
            var override = QraceControlLayer.DeviceOverride(name: name, kind: 0, number: 0, text: nil, flag: false)
            switch value {
            case .bool(let flag):
                override.kind = UInt32(QraceControlLayer.OverrideKind.flag.rawValue)
                override.flag = flag
            case .number(let number):
                override.kind = UInt32(QraceControlLayer.OverrideKind.number.rawValue)
                override.number = number
            case .string(let text):
                override.kind = UInt32(QraceControlLayer.OverrideKind.text.rawValue)
                override.text = text
            default:
                throw ControlError(.invalidInput, "\(name): an override is a number, a text or a truth value")
            }
            return override
        }
    }
}
