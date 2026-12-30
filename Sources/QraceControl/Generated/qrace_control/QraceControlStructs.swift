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
    /// One named acquisition of a sequencer, in the layout qblox-instruments returns. Its pointers are
    /// into a `QraceControlAcquisitions`, and valid until that is freed; an empty array is null, with a length
    /// of 0. A bin nothing was acquired into is NaN, with an `avg_cnt` of 0.
    struct Acquisition: Equatable {
        /// Zero-terminated.
        var name: String? = nil
        var index: UInt32 = 0
        var scopePath0: ScopePath = ScopePath()
        var scopePath1: ScopePath = ScopePath()
        /// The integrated input of each path, one value per bin.
        var integrationPath0: [Double] = []
        var integrationPath1: [Double] = []
        var threshold: [Double] = []
        var avgCnt: [UInt32] = []

        static func read(_ native: CQraceControl.QraceControlAcquisition) -> Acquisition {
            var value = Acquisition()
            value.name = readText(native.name)
            value.index = native.index
            value.scopePath0 = ScopePath.read(native.scope_path0)
            value.scopePath1 = ScopePath.read(native.scope_path1)
            value.integrationPath0 = readArray(native.integration_path0, native.integration_path0_length)
            value.integrationPath1 = readArray(native.integration_path1, native.integration_path1_length)
            value.threshold = readArray(native.threshold, native.threshold_length)
            value.avgCnt = readArray(native.avg_cnt, native.avg_cnt_length)
            return value
        }
    }

    /// What one acquisition label measured. Its pointers are into a `QraceControlResults`, and valid until
    /// that is freed; those of arrays a kind of values does not use are null, with a length of 0. A
    /// value nothing was acquired for is NaN.
    struct AcquisitionResult: Equatable {
        /// The acquisition label, zero-terminated.
        var label: String? = nil
        var protocol_: AcquisitionProtocol = .ssbIntegrationComplex
        var binMode: BinMode = .average
        /// How many repetitions the values hold: 1 if they were averaged into one.
        var repetitions: UInt32 = 0
        var kind: ValuesKind = .iq
        /// The values, or the I of points in the IQ plane.
        var values: [Double] = []
        /// The Q of points in the IQ plane, as many as `values`.
        var imaginary: [Double] = []
        /// Of a distribution: each count of triggers, and how many repetitions had it.
        var counts: [UInt32] = []
        var occurrences: [UInt32] = []
        /// Of time traces: where each window's times end in `values`.
        var traceEnds: [Int] = []

        func makeNative(_ arena: Arena) throws -> CQraceControl.QraceControlAcquisitionResult {
            var native = CQraceControl.QraceControlAcquisitionResult()
            native.label = try arena.copyText(label)
            native.protocol = protocol_.native
            native.bin_mode = binMode.native
            native.repetitions = repetitions
            native.kind = kind.native
            native.values = arena.copyArray(values)
            native.imaginary = arena.copyArray(imaginary)
            native.length = try getLength("length", [values.count, imaginary.count])
            native.counts = arena.copyArray(counts)
            native.occurrences = arena.copyArray(occurrences)
            native.distribution_length = try getLength("distribution_length", [counts.count, occurrences.count])
            native.trace_ends = arena.copyArray(traceEnds)
            native.trace_count = try getLength("trace_count", [traceEnds.count])
            return native
        }

        static func read(_ native: CQraceControl.QraceControlAcquisitionResult) -> AcquisitionResult {
            var value = AcquisitionResult()
            value.label = readText(native.label)
            value.protocol_ = AcquisitionProtocol.read(native.protocol)
            value.binMode = BinMode.read(native.bin_mode)
            value.repetitions = native.repetitions
            value.kind = ValuesKind.read(native.kind)
            value.values = readArray(native.values, native.length)
            value.imaginary = readArray(native.imaginary, native.length)
            value.counts = readArray(native.counts, native.distribution_length)
            value.occurrences = readArray(native.occurrences, native.distribution_length)
            value.traceEnds = readArray(native.trace_ends, native.trace_count)
            return value
        }
    }

    /// Room for what a program acquires, by name.
    struct AcquisitionSpec: Equatable {
        /// Zero-terminated.
        var name: String? = nil
        var numBins: UInt32 = 0
        /// The number the program refers to it by, or null for the cluster to pick one.
        var index: UInt32? = nil

        func makeNative(_ arena: Arena) throws -> CQraceControl.QraceControlAcquisitionSpec {
            var native = CQraceControl.QraceControlAcquisitionSpec()
            native.name = try arena.copyText(name)
            native.num_bins = numBins
            native.index = arena.copyOptional(index)
            return native
        }
    }

    /// The outputs, or the inputs, a sequencer's paths are connected to: those of path 0 (I) and
    /// those of path 1 (Q). A list of none may be null, with a length of 0.
    struct ChannelMap: Equatable {
        var path0: [UInt32] = []
        var path1: [UInt32] = []

        func makeNative(_ arena: Arena) throws -> CQraceControl.QraceControlChannelMap {
            var native = CQraceControl.QraceControlChannelMap()
            native.path0 = arena.copyArray(path0)
            native.path0_length = try getLength("path0_length", [path0.count])
            native.path1 = arena.copyArray(path1)
            native.path1_length = try getLength("path1_length", [path1.count])
            return native
        }

        static func read(_ native: CQraceControl.QraceControlChannelMap) -> ChannelMap {
            var value = ChannelMap()
            value.path0 = readArray(native.path0, native.path0_length)
            value.path1 = readArray(native.path1, native.path1_length)
            return value
        }
    }

    /// A complex number.
    struct Complex: Equatable {
        var re: Double = 0
        var im: Double = 0

        func makeNative(_ arena: Arena) throws -> CQraceControl.QraceControlComplex {
            var native = CQraceControl.QraceControlComplex()
            native.re = re
            native.im = im
            return native
        }
    }

    /// A value that replaces the device configuration's for one gate, by qblox-scheduler's name,
    /// such as `amp180`. `kind`, a `QraceControlOverrideKind`, says which of the values it is.
    struct DeviceOverride: Equatable {
        /// Zero-terminated.
        var name: String? = nil
        var kind: UInt32 = 0
        var number: Double = 0
        /// Zero-terminated, or null if `kind` is not `QRACE_CONTROL_OVERRIDE_TEXT`.
        var text: String? = nil
        var flag: Bool = false

        func makeNative(_ arena: Arena) throws -> CQraceControl.QraceControlDeviceOverride {
            var native = CQraceControl.QraceControlDeviceOverride()
            native.name = try arena.copyText(name)
            native.kind = kind
            native.number = number
            native.text = try arena.copyText(text)
            native.flag = flag
            return native
        }
    }

    /// A cluster's answer to `*IDN?`. Its strings are the cluster handle's, valid until it is closed.
    struct Identity: Equatable {
        var manufacturer: String? = nil
        var model: String? = nil
        /// Null if the cluster did not report it.
        var serial: String? = nil
        /// Null if the cluster did not report it.
        var firmwareVersion: String? = nil
        /// The version of the SCPI command set the firmware speaks.
        var scpiMajor: UInt32 = 0
        var scpiMinor: UInt32 = 0

        static func read(_ native: CQraceControl.QraceControlIdentity) -> Identity {
            var value = Identity()
            value.manufacturer = readText(native.manufacturer)
            value.model = readText(native.model)
            value.serial = readText(native.serial)
            value.firmwareVersion = readText(native.firmware_version)
            value.scpiMajor = native.scpi_major
            value.scpiMinor = native.scpi_minor
            return value
        }
    }

    /// A module in one of a cluster's slots.
    struct Module: Equatable {
        var slot: UInt32 = 0
        /// As the cluster names it, e.g. `cluster_qcm`; the cluster handle's, valid until it is closed.
        var model: String? = nil
        var isRf: Bool = false

        static func read(_ native: CQraceControl.QraceControlModule) -> Module {
            var value = Module()
            value.slot = native.slot
            value.model = readText(native.model)
            value.isRf = native.is_rf
            return value
        }
    }

    /// What one `output` is in each repetition. Its pointers are into a `QraceControlOutputs`, and valid
    /// until that is freed.
    struct Output: Equatable {
        /// The name of the variable, zero-terminated.
        var name: String? = nil
        var outputType: OutputType = .bool
        /// The width in bits an int or a uint is declared with; 0 if none.
        var width: UInt32 = 0
        /// None for one value; the size of a register of bits, or the dimensions of an array.
        var shape: [Int] = []
        /// The values repetition by repetition, elements in the order of their indexes, the last
        /// changing first. One of these is set, by the type: `bools` for bool and bit, `integers`
        /// for int and uint, `floats` for float and angle. The others are null.
        var bools: [Bool] = []
        var integers: [Int64] = []
        var floats: [Double] = []

        static func read(_ native: CQraceControl.QraceControlOutput) -> Output {
            var value = Output()
            value.name = readText(native.name)
            value.outputType = OutputType.read(native.output_type)
            value.width = native.width
            value.shape = readArray(native.shape, native.dimension_count)
            value.bools = readArray(native.bools, native.length)
            value.integers = readArray(native.integers, native.length)
            value.floats = readArray(native.floats, native.length)
            return value
        }
    }

    /// Where an operation goes: `rel_time` seconds from the point `ref_pt` of the operation
    /// labelled `ref_op` to its own point `ref_pt_new`. All zero and null, it starts when the one
    /// before it ends, or at the start of the schedule for the first.
    struct Placement: Equatable {
        /// The name others refer to it by, or null.
        var label: String? = nil
        var relTime: Double = 0
        /// The label of the operation it is placed against, or null for the one before it.
        var refOp: String? = nil
        /// A `QraceControlReferencePoint`, or 0 for the end.
        var refPt: UInt32 = 0
        /// A `QraceControlReferencePoint`, or 0 for the start.
        var refPtNew: UInt32 = 0

        func makeNative(_ arena: Arena) throws -> CQraceControl.QraceControlPlacement {
            var native = CQraceControl.QraceControlPlacement()
            native.label = try arena.copyText(label)
            native.rel_time = relTime
            native.ref_op = try arena.copyText(refOp)
            native.ref_pt = refPt
            native.ref_pt_new = refPtNew
            return native
        }
    }

    /// The raw input of one path: samples between -1 and 1, averaged over `avg_cnt` traces.
    struct ScopePath: Equatable {
        var data: [Double] = []
        var isOutOfRange: Bool = false
        var avgCnt: UInt32 = 0

        static func read(_ native: CQraceControl.QraceControlScopePath) -> ScopePath {
            var value = ScopePath()
            value.data = readArray(native.data, native.length)
            value.isOutOfRange = native.is_out_of_range
            value.avgCnt = native.avg_cnt
            return value
        }
    }

    /// A sequencer's status. Its pointers are into a `QraceControlSequencerReport`, and valid until that is
    /// freed; a list of no flags is null, with a count of 0.
    struct SequencerStatus: Equatable {
        var status: SequencerStatuses = .okay
        var state: SequencerStates = .idle
        /// Zero on firmware that reports none.
        var exitCode: Int32 = 0
        var infoFlags: [String?] = []
        var warnFlags: [String?] = []
        var errFlags: [String?] = []
        /// Zero-terminated, and empty if there is nothing in it.
        var log: String? = nil

        static func read(_ native: CQraceControl.QraceControlSequencerStatus) -> SequencerStatus {
            var value = SequencerStatus()
            value.status = SequencerStatuses.read(native.status)
            value.state = SequencerStates.read(native.state)
            value.exitCode = native.exit_code
            value.infoFlags = readArray(native.info_flags, native.info_flag_count).map { readText($0) }
            value.warnFlags = readArray(native.warn_flags, native.warn_flag_count).map { readText($0) }
            value.errFlags = readArray(native.err_flags, native.err_flag_count).map { readText($0) }
            value.log = readText(native.log)
            return value
        }
    }

    /// A module that was added to an SPI rack, at its address.
    struct SpiModule: Equatable {
        var address: UInt8 = 0
        var moduleType: SpiModuleType = .s4g

        static func read(_ native: CQraceControl.QraceControlSpiModule) -> SpiModule {
            var value = SpiModule()
            value.address = native.address
            value.moduleType = SpiModuleType.read(native.module_type)
            return value
        }
    }

    /// The modules that were added to an SPI rack: the first `count` of `modules`, in the order of
    /// their addresses.
    struct SpiModules: Equatable {
        var modules: [SpiModule] = []

        static func read(_ native: CQraceControl.QraceControlSpiModules) -> SpiModules {
            var value = SpiModules()
            value.modules = Array(readInPlace(native.modules).prefix(Int(native.count))).map { SpiModule.read($0) }
            return value
        }
    }

    /// One more place an operation may go: as `QraceControlPlacement`, from the operation labelled
    /// `ref_schedulable`, or from the start of the schedule if it is null. The operation starts at
    /// the latest of its places.
    struct TimingConstraint: Equatable {
        var relTime: Double = 0
        var refSchedulable: String? = nil
        var refPt: UInt32 = 0
        var refPtNew: UInt32 = 0

        func makeNative(_ arena: Arena) throws -> CQraceControl.QraceControlTimingConstraint {
            var native = CQraceControl.QraceControlTimingConstraint()
            native.rel_time = relTime
            native.ref_schedulable = try arena.copyText(refSchedulable)
            native.ref_pt = refPt
            native.ref_pt_new = refPtNew
            return native
        }
    }

    /// A waveform or a weight of a sequence, by name.
    struct Waveform: Equatable {
        /// Zero-terminated.
        var name: String? = nil
        /// The samples, each between -1 and 1; null if `length` is 0.
        var data: [Double] = []
        /// The number the program refers to it by, or null for the cluster to pick one.
        var index: UInt32? = nil

        func makeNative(_ arena: Arena) throws -> CQraceControl.QraceControlWaveform {
            var native = CQraceControl.QraceControlWaveform()
            native.name = try arena.copyText(name)
            native.data = arena.copyArray(data)
            native.length = try getLength("length", [data.count])
            native.index = arena.copyOptional(index)
            return native
        }
    }

}
