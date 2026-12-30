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
    /// How an acquisition was made.
    enum AcquisitionProtocol: Int {
        case ssbIntegrationComplex = 0
        case numericalSeparatedWeightedIntegration = 1
        case thresholdedIqIntegration = 2
        case trace = 3
        case triggerCount = 4
        case thresholdedTriggerCount = 5
        case timetag = 6
        case timetagTrace = 7

        static func read(_ native: CQraceControl.QraceControlAcquisitionProtocol) -> AcquisitionProtocol {
            guard let value = AcquisitionProtocol(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no AcquisitionProtocol: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlAcquisitionProtocol {
            CQraceControl.QraceControlAcquisitionProtocol(rawValue: numericCast(rawValue))
        }
    }

    /// What repeating the schedule did to an acquisition.
    enum BinMode: Int {
        case average = 0
        case append = 1
        case distribution = 2

        static func read(_ native: CQraceControl.QraceControlBinMode) -> BinMode {
            guard let value = BinMode(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no BinMode: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlBinMode {
            CQraceControl.QraceControlBinMode(rawValue: numericCast(rawValue))
        }
    }

    /// How the text of a document is written. Defined alike in `qrace_twin.h`.
    enum Format: Int {
        case json = 0
        case yaml = 1
        case toml = 2

        static func read(_ native: CQraceControl.QraceControlFormat) -> Format {
            guard let value = Format(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no Format: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlFormat {
            CQraceControl.QraceControlFormat(rawValue: numericCast(rawValue))
        }
    }

    /// A gate that is no more than its qubits, for `qrace_control_operation_gate`.
    enum Gate: Int {
        /// On one qubit, as each up to `QRACE_CONTROL_GATE_T_DAGGER`.
        case x = 1
        case y = 2
        case x90 = 3
        case y90 = 4
        case z = 5
        case z90 = 6
        case s = 7
        case sDagger = 8
        case t = 9
        case tDagger = 10
        /// On one qubit or more, as `QRACE_CONTROL_GATE_RESET`.
        case h = 11
        /// Waits for the qubits to relax.
        case reset = 12
        /// On a control and a target qubit, in that order, as `QRACE_CONTROL_GATE_CNOT`.
        case cz = 13
        case cnot = 14

        static func read(_ native: CQraceControl.QraceControlGate) -> Gate {
            guard let value = Gate(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no Gate: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlGate {
            CQraceControl.QraceControlGate(rawValue: numericCast(rawValue))
        }
    }

    /// How a numerical pulse's samples become samples on the instrument's time grid. 0 is
    /// `QRACE_CONTROL_INTERPOLATION_LINEAR`.
    enum Interpolation: Int {
        case linear = 1
        case nearest = 2
        case zero = 3
        case slinear = 4
        case quadratic = 5
        case cubic = 6

        static func read(_ native: CQraceControl.QraceControlInterpolation) -> Interpolation {
            guard let value = Interpolation(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no Interpolation: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlInterpolation {
            CQraceControl.QraceControlInterpolation(rawValue: numericCast(rawValue))
        }
    }

    /// How a loop is run. 0 is the default, which writes it out unless it is told otherwise.
    enum LoopStrategy: Int {
        /// The instrument runs the loop: its program has the body once.
        case realtime = 1
        /// The body is written out in the timed schedule, pass after pass.
        case unrolled = 2

        static func read(_ native: CQraceControl.QraceControlLoopStrategy) -> LoopStrategy {
            guard let value = LoopStrategy(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no LoopStrategy: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlLoopStrategy {
            CQraceControl.QraceControlLoopStrategy(rawValue: numericCast(rawValue))
        }
    }

    /// A setting of a module that is one number. The index says which output, input or oscillator.
    enum ModuleParameter: Int {
        /// Decibels, a whole even number. RF modules only.
        case outputAttenuation = 1
        /// Decibels, a whole even number. RF readout modules only.
        case inputAttenuation = 2
        /// Decibels, a whole number. Baseband readout modules only.
        case inputGain = 3
        /// Volts, on a baseband module's output.
        case dacOffset = 4
        /// Millivolts, on one path of an RF module's output: index 0 and 1 are output 0.
        case outputAmplifierOffset = 5
        /// Volts, on a readout module's input.
        case inputOffset = 6
        /// Hertz, a whole number. RF modules only. A control module has oscillator 0 for output 0
        /// and 1 for output 1; a readout module has only oscillator 1.
        case loFrequency = 7
        /// 1 if the local oscillator is on, else 0. RF modules only.
        case loEnabled = 8

        static func read(_ native: CQraceControl.QraceControlModuleParameter) -> ModuleParameter {
            guard let value = ModuleParameter(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no ModuleParameter: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlModuleParameter {
            CQraceControl.QraceControlModuleParameter(rawValue: numericCast(rawValue))
        }
    }

    /// The type an `output` is declared with, or the type of its elements.
    enum OutputType: Int {
        case bool = 0
        case int = 1
        case uint = 2
        case float = 3
        /// In radians.
        case angle = 4
        case bit = 5

        static func read(_ native: CQraceControl.QraceControlOutputType) -> OutputType {
            guard let value = OutputType(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no OutputType: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlOutputType {
            CQraceControl.QraceControlOutputType(rawValue: numericCast(rawValue))
        }
    }

    /// What a device override is.
    enum OverrideKind: Int {
        /// `number`.
        case number = 1
        /// `text`.
        case text = 2
        /// `flag`.
        case flag = 3

        static func read(_ native: CQraceControl.QraceControlOverrideKind) -> OverrideKind {
            guard let value = OverrideKind(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no OverrideKind: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlOverrideKind {
            CQraceControl.QraceControlOverrideKind(rawValue: numericCast(rawValue))
        }
    }

    /// A point of an operation that another is placed against. 0 is the default.
    enum ReferencePoint: Int {
        case start = 1
        case center = 2
        case end = 3

        static func read(_ native: CQraceControl.QraceControlReferencePoint) -> ReferencePoint {
            guard let value = ReferencePoint(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no ReferencePoint: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlReferencePoint {
            CQraceControl.QraceControlReferencePoint(rawValue: numericCast(rawValue))
        }
    }

    /// Where a sequencer is in a run.
    enum SequencerStates: Int {
        case idle = 0
        case armed = 1
        case running = 2
        /// The program has ended; the real-time part is still finishing.
        case q1Stopped = 3
        case stopped = 4

        static func read(_ native: CQraceControl.QraceControlSequencerStates) -> SequencerStates {
            guard let value = SequencerStates(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no SequencerStates: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlSequencerStates {
            CQraceControl.QraceControlSequencerStates(rawValue: numericCast(rawValue))
        }
    }

    /// How bad a sequencer's flags are.
    enum SequencerStatuses: Int {
        case okay = 0
        case warning = 1
        case error = 2

        static func read(_ native: CQraceControl.QraceControlSequencerStatuses) -> SequencerStatuses {
            guard let value = SequencerStatuses(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no SequencerStatuses: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlSequencerStatuses {
            CQraceControl.QraceControlSequencerStatuses(rawValue: numericCast(rawValue))
        }
    }

    /// The range of a DAC. Its 18 bits are spread over the span, so a narrower span has finer
    /// steps.
    enum Span: Int {
        /// 0 to 50 mA, on an S4g.
        case spanMaxUni = 0
        /// -50 to 50 mA, on an S4g.
        case spanMaxBi = 1
        /// -25 to 25 mA, on an S4g.
        case spanMinBi = 2
        /// 0 to 4 V, on a D5a.
        case span4vUni = 3
        /// -4 to 4 V, on a D5a.
        case span4vBi = 4
        /// 0 to 8 V, on a D5a.
        case span8vUni = 5
        /// -8 to 8 V, on a D5a.
        case span8vBi = 6
        /// -2 to 2 V, on a D5a.
        case span2vBi = 7

        static func read(_ native: CQraceControl.QraceControlSpan) -> Span {
            guard let value = Span(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no Span: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlSpan {
            CQraceControl.QraceControlSpan(rawValue: numericCast(rawValue))
        }
    }

    /// The type of a module of an SPI rack.
    enum SpiModuleType: Int {
        /// Four current sources.
        case s4g = 0
        /// Sixteen voltage sources.
        case d5a = 1

        static func read(_ native: CQraceControl.QraceControlSpiModuleType) -> SpiModuleType {
            guard let value = SpiModuleType(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no SpiModuleType: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlSpiModuleType {
            CQraceControl.QraceControlSpiModuleType(rawValue: numericCast(rawValue))
        }
    }

    /// What a call came to. Anything but `QRACE_CONTROL_OK` is a failure.
    enum Status: Int {
        case ok = 0
        /// The instrument could not be reached, or the connection broke.
        case connectionError = 1
        /// The instrument did not answer in time.
        case timeout = 2
        /// The instrument answered with something its protocol does not allow.
        case protocolError = 3
        /// The instrument reported an error of its own.
        case instrumentError = 4
        /// The instrument, or something asked of it, is not supported.
        case unsupported = 5
        /// The caller passed a value that cannot be used.
        case invalidInput = 6
        /// A fault in qrace-control itself.
        case internalError = 7
        /// The caller stopped what was being done before it was done.
        case stopped = 8

        static func read(_ native: Int32) -> Status {
            guard let value = Status(rawValue: Int(native)) else {
                fatalError("the library gave \(native), which is no Status: it is of another version")
            }
            return value
        }
    }

    /// What the time of a time tag is counted from. 0 is `QRACE_CONTROL_TIME_REF_START`.
    enum TimeRef: Int {
        case start = 1
        case end = 2
        case first = 3
        case timestamp = 4
        /// The first trigger on `time_ref_port`.
        case port = 5

        static func read(_ native: CQraceControl.QraceControlTimeRef) -> TimeRef {
            guard let value = TimeRef(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no TimeRef: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlTimeRef {
            CQraceControl.QraceControlTimeRef(rawValue: numericCast(rawValue))
        }
    }

    /// The trigger of a window whose time a time tag is. 0 is `QRACE_CONTROL_TIME_SOURCE_FIRST`.
    enum TimeSource: Int {
        case first = 1
        case second = 2
        case last = 3

        static func read(_ native: CQraceControl.QraceControlTimeSource) -> TimeSource {
            guard let value = TimeSource(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no TimeSource: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlTimeSource {
            CQraceControl.QraceControlTimeSource(rawValue: numericCast(rawValue))
        }
    }

    /// The counts of triggers a thresholded count is 1 for. 0 is
    /// `QRACE_CONTROL_TRIGGER_CONDITION_GREATER_THAN_EQUAL_TO`.
    enum TriggerCondition: Int {
        case lessThan = 1
        case greaterThanEqualTo = 2

        static func read(_ native: CQraceControl.QraceControlTriggerCondition) -> TriggerCondition {
            guard let value = TriggerCondition(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no TriggerCondition: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlTriggerCondition {
            CQraceControl.QraceControlTriggerCondition(rawValue: numericCast(rawValue))
        }
    }

    /// Which of the measurements a conditional operation is on came to 1 for it to be done. 0 is
    /// `QRACE_CONTROL_TRIGGER_OPERATOR_OR`.
    enum TriggerOperator: Int {
        case or = 1
        case nor = 2
        case and = 3
        case nand = 4
        case xor = 5
        case xnor = 6

        static func read(_ native: CQraceControl.QraceControlTriggerOperator) -> TriggerOperator {
            guard let value = TriggerOperator(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no TriggerOperator: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlTriggerOperator {
            CQraceControl.QraceControlTriggerOperator(rawValue: numericCast(rawValue))
        }
    }

    /// Which arrays of a `QraceControlAcquisitionResult` hold its values.
    enum ValuesKind: Int {
        /// Points in the IQ plane: `values` is I and `imaginary` is Q.
        case iq = 0
        /// 0 or 1 per value, or the fraction that were 1: `values`.
        case thresholded = 1
        /// Counts of triggers: `values`.
        case counts = 2
        /// How many repetitions had each count of triggers: `counts` and `occurrences`.
        case distribution = 3
        /// Times of time tags, in nanoseconds: `values`.
        case times = 4
        /// The times of the triggers of each window, in nanoseconds, one after the other in
        /// `values`: window `k` ends before `trace_ends[k]`.
        case timeTraces = 5

        static func read(_ native: CQraceControl.QraceControlValuesKind) -> ValuesKind {
            guard let value = ValuesKind(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no ValuesKind: it is of another version")
            }
            return value
        }

        var native: CQraceControl.QraceControlValuesKind {
            CQraceControl.QraceControlValuesKind(rawValue: numericCast(rawValue))
        }
    }

}
