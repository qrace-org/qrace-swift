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
// Generated from the abi.json of qrace_twin by qrace-control-bindgen. Do not edit.

import CQraceTwin

extension QraceTwinLayer {
    /// Where a twin's instruments listen, which a program connects to as to real instruments.
    struct Addresses: Equatable {
        /// The cluster's, as `HOST:PORT`.
        var cluster: String? = nil
        /// `rack_count` racks, in the order of their names.
        var racks: [Rack] = []
        /// `other_cluster_count` further clusters, in the order of their names.
        var otherClusters: [ClusterAddress] = []

        static func read(_ native: CQraceTwin.QraceTwinAddresses) -> Addresses {
            var value = Addresses()
            value.cluster = readText(native.cluster)
            value.racks = readArray(native.racks, native.rack_count).map { Rack.read($0) }
            value.otherClusters = readArray(native.other_clusters, native.other_cluster_count).map { ClusterAddress.read($0) }
            return value
        }
    }

    /// A coupler's DC bias: an output of a module of an SPI rack.
    struct BiasLine: Equatable {
        var coupler: String? = nil
        /// The name of the rack.
        var component: String? = nil
        /// The module's address in the rack, from 1 to 15.
        var module: UInt8 = 0
        /// The output's index on the module.
        var dac: UInt8 = 0
        /// The resistance, in ohms, that turns the voltage of a D5a into a current; null on an S4g.
        var resistance: Double? = nil

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinBiasLine {
            var native = CQraceTwin.QraceTwinBiasLine()
            native.coupler = try arena.copyText(coupler)
            native.component = try arena.copyText(component)
            native.module = module
            native.dac = dac
            native.resistance = arena.copyOptional(resistance)
            return native
        }

        static func read(_ native: CQraceTwin.QraceTwinBiasLine) -> BiasLine {
            var value = BiasLine()
            value.coupler = readText(native.coupler)
            value.component = readText(native.component)
            value.module = native.module
            value.dac = native.dac
            value.resistance = native.resistance.map { $0.pointee }
            return value
        }
    }

    /// A chip: each array holds its count of values, and is null if that is 0. A number that may be
    /// left out is null if it is.
    struct ChipValues: Equatable {
        var transmons: [Transmon] = []
        var resonators: [Resonator] = []
        var couplers: [Coupler] = []
        /// Whether two driven transmons pick up the static ZZ of the parked coupler between them;
        /// true if null.
        var staticZz: Bool? = nil
        /// What seeds the noise; fresh for each twin if null.
        var noiseSeed: UInt64? = nil
        /// How many bins a turn of a flux pulse's carrier phase is rounded to; exact if null.
        var fluxPhaseBins: UInt32? = nil

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinChipValues {
            var native = CQraceTwin.QraceTwinChipValues()
            native.transmons = arena.copyArray(try transmons.map { try $0.makeNative(arena) })
            native.transmon_count = try getLength("transmon_count", [transmons.count])
            native.resonators = arena.copyArray(try resonators.map { try $0.makeNative(arena) })
            native.resonator_count = try getLength("resonator_count", [resonators.count])
            native.couplers = arena.copyArray(try couplers.map { try $0.makeNative(arena) })
            native.coupler_count = try getLength("coupler_count", [couplers.count])
            native.static_zz = arena.copyOptional(staticZz)
            native.noise_seed = arena.copyOptional(noiseSeed)
            native.flux_phase_bins = arena.copyOptional(fluxPhaseBins)
            return native
        }

        static func read(_ native: CQraceTwin.QraceTwinChipValues) -> ChipValues {
            var value = ChipValues()
            value.transmons = readArray(native.transmons, native.transmon_count).map { Transmon.read($0) }
            value.resonators = readArray(native.resonators, native.resonator_count).map { Resonator.read($0) }
            value.couplers = readArray(native.couplers, native.coupler_count).map { Coupler.read($0) }
            value.staticZz = native.static_zz.map { $0.pointee }
            value.noiseSeed = native.noise_seed.map { $0.pointee }
            value.fluxPhaseBins = native.flux_phase_bins.map { $0.pointee }
            return value
        }
    }

    /// A further cluster of a twin of several. Zeros and nulls but for `name` are the defaults.
    struct Cluster: Equatable {
        /// The name the wiring gives it.
        var name: String? = nil
        /// Its local port; 0 picks a free one.
        var port: UInt16 = 0
        /// `module_count` modules, as those of `QraceTwinOptions`.
        var modules: [Module] = []

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinCluster {
            var native = CQraceTwin.QraceTwinCluster()
            native.name = try arena.copyText(name)
            native.port = port
            native.modules = arena.copyArray(try modules.map { try $0.makeNative(arena) })
            native.module_count = try getLength("module_count", [modules.count])
            return native
        }
    }

    /// Where a further cluster of a twin of several listens.
    struct ClusterAddress: Equatable {
        var name: String? = nil
        /// `HOST:PORT`.
        var address: String? = nil

        static func read(_ native: CQraceTwin.QraceTwinClusterAddress) -> ClusterAddress {
            var value = ClusterAddress()
            value.name = readText(native.name)
            value.address = readText(native.address)
            return value
        }
    }

    /// An RF output or input of a module of a cluster, and the gain of the cable on it.
    struct Connector: Equatable {
        /// The name of the cluster.
        var component: String? = nil
        /// The module's slot, from 1.
        var slot: UInt32 = 0
        var index: UInt32 = 0
        /// In dB, attenuators and amplifiers together.
        var gain: Double = 0

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinConnector {
            var native = CQraceTwin.QraceTwinConnector()
            native.component = try arena.copyText(component)
            native.slot = slot
            native.index = index
            native.gain = gain
            return native
        }

        static func read(_ native: CQraceTwin.QraceTwinConnector) -> Connector {
            var value = Connector()
            value.component = readText(native.component)
            value.slot = native.slot
            value.index = native.index
            value.gain = native.gain
            return value
        }
    }

    /// A flux-tunable coupler, by its name. A number that may be left out is null if it is.
    struct Coupler: Equatable {
        var name: String? = nil
        /// The names of the transmons it couples.
        var transmons: [String?] = Array(repeating: nil, count: 2)
        /// Of its transition from |0> to |1> at zero flux, in Hz.
        var maxFrequency: Double = 0
        /// The part of its Josephson energy left at half a flux quantum, from 0 to 1.
        var asymmetry: Double = 0
        /// In Hz; below 0.
        var anharmonicity: Double = 0
        /// Its exchange coupling to each of its transmons, in their order, in Hz.
        var couplings: [Double] = Array(repeating: 0, count: 2)
        /// The exchange coupling between its transmons themselves, in Hz.
        var directCoupling: Double = 0
        /// Its relaxation time, in seconds; null if it does not decay.
        var t1: Double? = nil
        /// Its dephasing time, in seconds; given with `t1`.
        var t2: Double? = nil
        /// Its flux, in flux quanta, without a current or a pulse.
        var fluxOffset: Double = 0
        /// The flux, in flux quanta, of an ampere of DC current.
        var fluxPerCurrent: Double = 0
        /// The flux, in flux quanta, of an amplitude of 1 on its flux line at the chip; not 0.
        var fluxPerAmplitude: Double = 0

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinCoupler {
            var native = CQraceTwin.QraceTwinCoupler()
            native.name = try arena.copyText(name)
            try copyInPlace(try transmons.map { try arena.copyText($0) }, to: &native.transmons, isWhole: true)
            native.max_frequency = maxFrequency
            native.asymmetry = asymmetry
            native.anharmonicity = anharmonicity
            try copyInPlace(couplings, to: &native.couplings, isWhole: true)
            native.direct_coupling = directCoupling
            native.t1 = arena.copyOptional(t1)
            native.t2 = arena.copyOptional(t2)
            native.flux_offset = fluxOffset
            native.flux_per_current = fluxPerCurrent
            native.flux_per_amplitude = fluxPerAmplitude
            return native
        }

        static func read(_ native: CQraceTwin.QraceTwinCoupler) -> Coupler {
            var value = Coupler()
            value.name = readText(native.name)
            value.transmons = readInPlace(native.transmons).map { readText($0) }
            value.maxFrequency = native.max_frequency
            value.asymmetry = native.asymmetry
            value.anharmonicity = native.anharmonicity
            value.couplings = readInPlace(native.couplings)
            value.directCoupling = native.direct_coupling
            value.t1 = native.t1.map { $0.pointee }
            value.t2 = native.t2.map { $0.pointee }
            value.fluxOffset = native.flux_offset
            value.fluxPerCurrent = native.flux_per_current
            value.fluxPerAmplitude = native.flux_per_amplitude
            return value
        }
    }

    /// What a transmon's drive line plays that also reaches another transmon.
    struct Crosstalk: Equatable {
        /// The transmon whose drive line it is.
        var line: String? = nil
        /// The transmon it also reaches.
        var transmon: String? = nil
        /// Its amplitude at that transmon, against the line's at its own.
        var gain: Double = 0
        /// How far its carrier is ahead there of the line's at its own, in degrees.
        var phase: Double = 0

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinCrosstalk {
            var native = CQraceTwin.QraceTwinCrosstalk()
            native.line = try arena.copyText(line)
            native.transmon = try arena.copyText(transmon)
            native.gain = gain
            native.phase = phase
            return native
        }

        static func read(_ native: CQraceTwin.QraceTwinCrosstalk) -> Crosstalk {
            var value = Crosstalk()
            value.line = readText(native.line)
            value.transmon = readText(native.transmon)
            value.gain = native.gain
            value.phase = native.phase
            return value
        }
    }

    /// The drive line of a transmon.
    struct Drive: Equatable {
        var transmon: String? = nil
        var connector: Connector = Connector()

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinDrive {
            var native = CQraceTwin.QraceTwinDrive()
            native.transmon = try arena.copyText(transmon)
            native.connector = try connector.makeNative(arena)
            return native
        }

        static func read(_ native: CQraceTwin.QraceTwinDrive) -> Drive {
            var value = Drive()
            value.transmon = readText(native.transmon)
            value.connector = Connector.read(native.connector)
            return value
        }
    }

    /// A readout feedline: the resonators hanging on it, and where it meets the cluster.
    struct Feedline: Equatable {
        /// The names of the `transmon_count` transmons whose resonators hang on it.
        var transmons: [String?] = []
        /// The output that drives it.
        var source: Connector = Connector()
        /// The input it reaches.
        var sink: Connector = Connector()
        /// The standard deviation of the I, and of the Q, averaged over a microsecond, in full-scale
        /// units.
        var noise: Double = 0
        /// The time of flight from its output to its input, in ns.
        var delay: Int64 = 0

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinFeedline {
            var native = CQraceTwin.QraceTwinFeedline()
            native.transmons = arena.copyArray(try transmons.map { try arena.copyText($0) })
            native.transmon_count = try getLength("transmon_count", [transmons.count])
            native.source = try source.makeNative(arena)
            native.sink = try sink.makeNative(arena)
            native.noise = noise
            native.delay = delay
            return native
        }

        static func read(_ native: CQraceTwin.QraceTwinFeedline) -> Feedline {
            var value = Feedline()
            value.transmons = readArray(native.transmons, native.transmon_count).map { readText($0) }
            value.source = Connector.read(native.source)
            value.sink = Connector.read(native.sink)
            value.noise = native.noise
            value.delay = native.delay
            return value
        }
    }

    /// A coupler's flux line.
    struct FluxLine: Equatable {
        var coupler: String? = nil
        var port: Connector = Connector()
        /// The frequency of the local oscillator that mixes an RF output down, in Hz; null for a
        /// baseband output.
        var mixerFrequency: Double? = nil

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinFluxLine {
            var native = CQraceTwin.QraceTwinFluxLine()
            native.coupler = try arena.copyText(coupler)
            native.port = try port.makeNative(arena)
            native.mixer_frequency = arena.copyOptional(mixerFrequency)
            return native
        }

        static func read(_ native: CQraceTwin.QraceTwinFluxLine) -> FluxLine {
            var value = FluxLine()
            value.coupler = readText(native.coupler)
            value.port = Connector.read(native.port)
            value.mixerFrequency = native.mixer_frequency.map { $0.pointee }
            return value
        }
    }

    /// A module of a twin's cluster, in a slot.
    struct Module: Equatable {
        var slot: UInt32 = 0
        var moduleType: ModuleType = .qcm

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinModule {
            var native = CQraceTwin.QraceTwinModule()
            native.slot = slot
            native.module_type = moduleType.native
            return native
        }
    }

    /// How a twin is started. Zeros and nulls are the defaults.
    struct Options: Equatable {
        /// The name the wiring gives the cluster; `cluster` if null.
        var cluster: String? = nil
        /// The cluster's local port; 0 picks a free one.
        var port: UInt16 = 0
        /// What the noise starts from, in place of the chip's `noise_seed`; the chip's if null.
        var seed: UInt64? = nil
        /// `module_count` modules, each in a slot the wiring would give another module. Each other
        /// slot the wiring names gets the module it needs.
        var modules: [Module] = []
        /// The answer to `*IDN?`; that of a cluster if null.
        var idn: String? = nil
        /// `other_cluster_count` further clusters, besides `cluster`; none if 0.
        var otherClusters: [Cluster] = []

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinOptions {
            var native = CQraceTwin.QraceTwinOptions()
            native.cluster = try arena.copyText(cluster)
            native.port = port
            native.seed = arena.copyOptional(seed)
            native.modules = arena.copyArray(try modules.map { try $0.makeNative(arena) })
            native.module_count = try getLength("module_count", [modules.count])
            native.idn = try arena.copyText(idn)
            native.other_clusters = arena.copyArray(try otherClusters.map { try $0.makeNative(arena) })
            native.other_cluster_count = try getLength("other_cluster_count", [otherClusters.count])
            return native
        }
    }

    /// Where an SPI rack of a twin listens.
    struct Rack: Equatable {
        var name: String? = nil
        /// `socket://HOST:PORT`.
        var address: String? = nil

        static func read(_ native: CQraceTwin.QraceTwinRack) -> Rack {
            var value = Rack()
            value.name = readText(native.name)
            value.address = readText(native.address)
            return value
        }
    }

    /// A transmon's readout resonator, by the name of its transmon.
    struct Resonator: Equatable {
        var name: String? = nil
        /// Of its dip with its transmon in |0>, at a weak readout, in Hz.
        var frequency: Double = 0
        /// The shift of its dip, in Hz, with its transmon in |1>; not 0.
        var dispersiveShift: Double = 0
        /// Of its dip at a readout too strong for the transmon to shift it, in Hz.
        var bareFrequency: Double = 0
        /// The amplitude at the chip at which its dip is half way to its bare frequency.
        var criticalAmplitude: Double = 0
        var internalQuality: Double = 0
        var couplingQuality: Double = 0

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinResonator {
            var native = CQraceTwin.QraceTwinResonator()
            native.name = try arena.copyText(name)
            native.frequency = frequency
            native.dispersive_shift = dispersiveShift
            native.bare_frequency = bareFrequency
            native.critical_amplitude = criticalAmplitude
            native.internal_quality = internalQuality
            native.coupling_quality = couplingQuality
            return native
        }

        static func read(_ native: CQraceTwin.QraceTwinResonator) -> Resonator {
            var value = Resonator()
            value.name = readText(native.name)
            value.frequency = native.frequency
            value.dispersiveShift = native.dispersive_shift
            value.bareFrequency = native.bare_frequency
            value.criticalAmplitude = native.critical_amplitude
            value.internalQuality = native.internal_quality
            value.couplingQuality = native.coupling_quality
            return value
        }
    }

    /// A fixed-frequency transmon of a chip, by its name.
    struct Transmon: Equatable {
        var name: String? = nil
        /// Of the transition from |0> to |1>, in Hz.
        var frequency: Double = 0
        /// The frequency of |1> to |2> less that of |0> to |1>, in Hz; below 0.
        var anharmonicity: Double = 0
        /// The Rabi frequency, in Hz, of a resonant drive of amplitude 1 at the chip.
        var rabiFrequency: Double = 0
        /// The relaxation time, in seconds.
        var t1: Double = 0
        /// The dephasing time, in seconds: at most twice `t1`.
        var t2: Double = 0
        var phaseDirection: PhaseDirection = .behind
        /// The population of |1> that it relaxes to, as its bath excites it, from 0 up to 0.5.
        var residualPopulation: Double = 0
        /// How far its frequency wanders, in Hz over the square root of a second the chip plays.
        var frequencyDrift: Double = 0

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinTransmon {
            var native = CQraceTwin.QraceTwinTransmon()
            native.name = try arena.copyText(name)
            native.frequency = frequency
            native.anharmonicity = anharmonicity
            native.rabi_frequency = rabiFrequency
            native.t1 = t1
            native.t2 = t2
            native.phase_direction = phaseDirection.native
            native.residual_population = residualPopulation
            native.frequency_drift = frequencyDrift
            return native
        }

        static func read(_ native: CQraceTwin.QraceTwinTransmon) -> Transmon {
            var value = Transmon()
            value.name = readText(native.name)
            value.frequency = native.frequency
            value.anharmonicity = native.anharmonicity
            value.rabiFrequency = native.rabi_frequency
            value.t1 = native.t1
            value.t2 = native.t2
            value.phaseDirection = PhaseDirection.read(native.phase_direction)
            value.residualPopulation = native.residual_population
            value.frequencyDrift = native.frequency_drift
            return value
        }
    }

    /// A wiring: each array holds its count of values, and is null if that is 0.
    struct WiringValues: Equatable {
        var drives: [Drive] = []
        var feedlines: [Feedline] = []
        var fluxes: [FluxLine] = []
        var biases: [BiasLine] = []
        var crosstalk: [Crosstalk] = []
        /// The names of the clusters that SYNQ joins, which share their reference.
        var synq: [String?] = []

        func makeNative(_ arena: Arena) throws -> CQraceTwin.QraceTwinWiringValues {
            var native = CQraceTwin.QraceTwinWiringValues()
            native.drives = arena.copyArray(try drives.map { try $0.makeNative(arena) })
            native.drive_count = try getLength("drive_count", [drives.count])
            native.feedlines = arena.copyArray(try feedlines.map { try $0.makeNative(arena) })
            native.feedline_count = try getLength("feedline_count", [feedlines.count])
            native.fluxes = arena.copyArray(try fluxes.map { try $0.makeNative(arena) })
            native.flux_count = try getLength("flux_count", [fluxes.count])
            native.biases = arena.copyArray(try biases.map { try $0.makeNative(arena) })
            native.bias_count = try getLength("bias_count", [biases.count])
            native.crosstalk = arena.copyArray(try crosstalk.map { try $0.makeNative(arena) })
            native.crosstalk_count = try getLength("crosstalk_count", [crosstalk.count])
            native.synq = arena.copyArray(try synq.map { try arena.copyText($0) })
            native.synq_count = try getLength("synq_count", [synq.count])
            return native
        }

        static func read(_ native: CQraceTwin.QraceTwinWiringValues) -> WiringValues {
            var value = WiringValues()
            value.drives = readArray(native.drives, native.drive_count).map { Drive.read($0) }
            value.feedlines = readArray(native.feedlines, native.feedline_count).map { Feedline.read($0) }
            value.fluxes = readArray(native.fluxes, native.flux_count).map { FluxLine.read($0) }
            value.biases = readArray(native.biases, native.bias_count).map { BiasLine.read($0) }
            value.crosstalk = readArray(native.crosstalk, native.crosstalk_count).map { Crosstalk.read($0) }
            value.synq = readArray(native.synq, native.synq_count).map { readText($0) }
            return value
        }
    }

}
