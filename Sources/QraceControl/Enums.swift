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


/// How an acquisition was made, by qblox-scheduler's names.
public enum AcquisitionProtocol: Int, Sendable {
    /// Points of the IQ plane, demodulated and integrated with a square weight.
    case ssbIntegrationComplex = 0
    /// Points of the IQ plane, integrated with weights of their own.
    case numericalSeparatedWeightedIntegration = 1
    /// A 0 or a 1, by the side of a threshold the point is on.
    case thresholdedIqIntegration = 2
    /// The signal itself, sample by sample.
    case trace = 3
    /// How many triggers there were.
    case triggerCount = 4
    /// A 0 or a 1, by whether there were as many triggers as a threshold.
    case thresholdedTriggerCount = 5
    /// When a trigger came.
    case timetag = 6
    /// When each trigger of a window came.
    case timetagTrace = 7
}

/// What repeating a program did to an acquisition.
public enum BinMode: Int, Sendable {
    /// The repetitions were averaged into one.
    case average = 0
    /// Each repetition has values of its own.
    case append = 1
    /// The repetitions were counted by what they measured.
    case distribution = 2
}

/// The type of a module of a twin's cluster.
public enum ModuleType: Int, Sendable {
    /// A control module.
    case qcm = 0
    /// A control module that mixes to radio frequencies.
    case qcmRf = 1
    /// A readout module.
    case qrm = 2
    /// A readout module that mixes to radio frequencies.
    case qrmRf = 3
    /// A module of digital channels, which times triggers.
    case qtm = 4
}

/// How a pulse is read between its samples.
public enum Interpolation: Int, Sendable {
    case linear = 1
    case nearest = 2
    case zero = 3
    case slinear = 4
    case quadratic = 5
    case cubic = 6
}

/// Who runs a loop: the instrument, or the schedule with its body written out.
public enum LoopStrategy: Int, Sendable {
    case realtime = 1
    case unrolled = 2
}

/// A setting of a module that is one number.
public enum ModuleParameter: Int, Sendable {
    case outputAttenuation = 1
    case inputAttenuation = 2
    case inputGain = 3
    case dacOffset = 4
    case outputAmplifierOffset = 5
    case inputOffset = 6
    case loFrequency = 7
    case loEnabled = 8
}

/// The type of an `output` of a program.
public enum OutputType: Int, Sendable {
    case bool = 0
    case int = 1
    case uint = 2
    case float = 3
    case angle = 4
    case bit = 5
}

/// A point of an operation that another is placed against.
public enum ReferencePoint: Int, Sendable {
    case start = 1
    case center = 2
    case end = 3
}

/// What a sequencer is doing.
public enum SequencerState: Int, Sendable {
    case idle = 0
    case armed = 1
    case running = 2
    case q1Stopped = 3
    case stopped = 4
}

/// Whether all is well with a sequencer.
public enum SequencerHealth: Int, Sendable {
    case okay = 0
    case warning = 1
    case error = 2
}

/// The span of a DAC: the `rangeMax` and `rangeMin` ones are of an S4g, those in volts of a D5a.
public enum Span: Int, Sendable {
    case rangeMaxUni = 0
    case rangeMaxBi = 1
    case rangeMinBi = 2
    case range4vUni = 3
    case range4vBi = 4
    case range8vUni = 5
    case range8vBi = 6
    case range2vBi = 7
}

/// A module of an SPI rack: four current sources, or sixteen voltage sources.
public enum SpiModuleType: Int, Sendable {
    case s4g = 0
    case d5a = 1
}

/// What the time of a timetag is measured from.
public enum TimeRef: Int, Sendable {
    case start = 1
    case end = 2
    case first = 3
    case timestamp = 4
    case port = 5
}

/// Which trigger of a window a timetag is of.
public enum TimeSource: Int, Sendable {
    case first = 1
    case second = 2
    case last = 3
}

/// When a count of triggers is a 1.
public enum TriggerCondition: Int, Sendable {
    case lessThan = 1
    case greaterThanEqualTo = 2
}

/// How the triggers of several labels make one.
public enum TriggerOperator: Int, Sendable {
    case or = 1
    case nor = 2
    case and = 3
    case nand = 4
    case xor = 5
    case xnor = 6
}

/// Which way the phase of a transmon turns.
public enum PhaseDirection: Int, Sendable {
    case behind = 0
    case ahead = 1
}
