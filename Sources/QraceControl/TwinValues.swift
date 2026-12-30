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



/// A transmon of a chip: frequencies in hertz, times in seconds.
public struct Transmon: Hashable, Sendable {
    public var frequency: Double
    public var anharmonicity: Double
    public var rabiFrequency: Double
    public var t1: Double
    public var t2: Double
    public var phaseDirection: PhaseDirection
    public var residualPopulation: Double
    public var frequencyDrift: Double

    public init(
        frequency: Double,
        anharmonicity: Double,
        rabiFrequency: Double,
        t1: Double,
        t2: Double,
        phaseDirection: PhaseDirection = .behind,
        residualPopulation: Double = 0,
        frequencyDrift: Double = 0
    ) {
        self.frequency = frequency
        self.anharmonicity = anharmonicity
        self.rabiFrequency = rabiFrequency
        self.t1 = t1
        self.t2 = t2
        self.phaseDirection = phaseDirection
        self.residualPopulation = residualPopulation
        self.frequencyDrift = frequencyDrift
    }
}

/// The readout resonator of a transmon.
public struct Resonator: Hashable, Sendable {
    public var frequency: Double
    public var dispersiveShift: Double
    public var bareFrequency: Double
    public var criticalAmplitude: Double
    public var internalQuality: Double
    public var couplingQuality: Double

    public init(
        frequency: Double,
        dispersiveShift: Double,
        bareFrequency: Double,
        criticalAmplitude: Double,
        internalQuality: Double,
        couplingQuality: Double
    ) {
        self.frequency = frequency
        self.dispersiveShift = dispersiveShift
        self.bareFrequency = bareFrequency
        self.criticalAmplitude = criticalAmplitude
        self.internalQuality = internalQuality
        self.couplingQuality = couplingQuality
    }
}

/// A flux-tunable coupler of two `transmons`.
public struct Coupler: Hashable, Sendable {
    public var transmons: [String]
    public var maxFrequency: Double
    public var anharmonicity: Double
    public var couplings: [Double]
    public var fluxPerAmplitude: Double
    public var asymmetry: Double
    public var directCoupling: Double
    public var t1: Double?
    public var t2: Double?
    public var fluxOffset: Double
    public var fluxPerCurrent: Double

    public init(
        transmons: [String],
        maxFrequency: Double,
        anharmonicity: Double,
        couplings: [Double],
        fluxPerAmplitude: Double,
        asymmetry: Double = 0,
        directCoupling: Double = 0,
        t1: Double? = nil,
        t2: Double? = nil,
        fluxOffset: Double = 0,
        fluxPerCurrent: Double = 0
    ) {
        self.transmons = transmons
        self.maxFrequency = maxFrequency
        self.anharmonicity = anharmonicity
        self.couplings = couplings
        self.fluxPerAmplitude = fluxPerAmplitude
        self.asymmetry = asymmetry
        self.directCoupling = directCoupling
        self.t1 = t1
        self.t2 = t2
        self.fluxOffset = fluxOffset
        self.fluxPerCurrent = fluxPerCurrent
    }
}

/// An RF output or input of a module of the cluster `component`, and the gain of its cable, in dB.
public struct Connector: Hashable, Sendable {
    public var component: String
    public var slot: Int
    public var index: Int
    public var gain: Double

    public init(component: String, slot: Int, index: Int, gain: Double = 0) {
        self.component = component
        self.slot = slot
        self.index = index
        self.gain = gain
    }
}

/// The line that the resonators of some transmons hang on, from the output `source` to the input `sink`.
public struct Feedline: Hashable, Sendable {
    public var transmons: [String]
    public var source: Connector
    public var sink: Connector
    public var noise: Double
    public var delay: Int

    public init(transmons: [String], source: Connector, sink: Connector, noise: Double = 0, delay: Int = 0) {
        self.transmons = transmons
        self.source = source
        self.sink = sink
        self.noise = noise
        self.delay = delay
    }
}

/// The flux line of a coupler, on the output `port`.
public struct FluxLine: Hashable, Sendable {
    public var port: Connector
    public var mixerFrequency: Double?

    public init(port: Connector, mixerFrequency: Double? = nil) {
        self.port = port
        self.mixerFrequency = mixerFrequency
    }
}

/// The DC bias of a coupler: the output `dac` of the module at `module` of an SPI rack.
public struct BiasLine: Hashable, Sendable {
    public var component: String
    public var module: Int
    public var dac: Int
    public var resistance: Double?

    public init(component: String, module: Int, dac: Int, resistance: Double? = nil) {
        self.component = component
        self.module = module
        self.dac = dac
        self.resistance = resistance
    }
}

/// What the drive line of the transmon `line` plays that also reaches `transmon`.
public struct Crosstalk: Hashable, Sendable {
    public var line: String
    public var transmon: String
    public var gain: Double
    public var phase: Double

    public init(line: String, transmon: String, gain: Double, phase: Double = 0) {
        self.line = line
        self.transmon = transmon
        self.gain = gain
        self.phase = phase
    }
}

/// A further cluster of a twin: the port it listens on, or a free one, and its modules by slot.
public struct OtherCluster: Hashable, Sendable {
    public var port: UInt16?
    public var modules: [Int: ModuleType]

    public init(port: UInt16? = nil, modules: [Int: ModuleType] = [:]) {
        self.port = port
        self.modules = modules
    }
}
