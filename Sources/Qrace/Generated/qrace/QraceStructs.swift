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
// Generated from the abi.json of qrace by qrace-control-bindgen. Do not edit.

import CQrace

extension QraceLayer {
    /// What a server says of a quantum computer.
    struct BackendInfo: Equatable {
        /// Zero-terminated text the backend owns, valid until it is freed, as are the two below.
        var name: String? = nil
        var version_: String? = nil
        /// What its owners say of it, or empty text.
        var description: String? = nil
        var numQubits: Int = 0
        var isOnline: Bool = false
        var isSimulator: Bool = false

        static func read(_ native: CQrace.QraceBackendInfo) -> BackendInfo {
            var value = BackendInfo()
            value.name = readText(native.name)
            value.version_ = readText(native.version)
            value.description = readText(native.description)
            value.numQubits = native.num_qubits
            value.isOnline = native.is_online
            value.isSimulator = native.is_simulator
            return value
        }
    }

    /// A complex number: a real and an imaginary part.
    struct Complex: Equatable {
        var re: Double = 0
        var im: Double = 0

        func makeNative(_ arena: Arena) throws -> CQrace.QraceComplex {
            var native = CQrace.QraceComplex()
            native.re = re
            native.im = im
            return native
        }

        static func read(_ native: CQrace.QraceComplex) -> Complex {
            var value = Complex()
            value.re = native.re
            value.im = native.im
            return value
        }
    }

    /// One key and its count: a value of the bits and how many shots measured it, or the name of
    /// an operation and how many of it a circuit has.
    struct Count: Equatable {
        /// A value of the bits is written as Qiskit writes it: a character a bit, the first bit of
        /// a register last, and the registers apart by a space, the first register last.
        /// Zero-terminated text the counts own, valid until the counts are freed.
        var key: String? = nil
        var count: UInt64 = 0

        static func read(_ native: CQrace.QraceCount) -> Count {
            var value = Count()
            value.key = readText(native.key)
            value.count = native.count
            return value
        }
    }

    /// Two qubits of a device that a gate can be on, whichever is the first.
    struct Coupling: Equatable {
        var qubit1: Int = 0
        var qubit2: Int = 0

        func makeNative(_ arena: Arena) throws -> CQrace.QraceCoupling {
            var native = CQrace.QraceCoupling()
            native.qubit1 = qubit1
            native.qubit2 = qubit2
            return native
        }

        static func read(_ native: CQrace.QraceCoupling) -> Coupling {
            var value = Coupling()
            value.qubit1 = native.qubit1
            value.qubit2 = native.qubit2
            return value
        }
    }

    /// How a job was measured.
    struct JobDataInfo: Equatable {
        /// Zero-terminated text the data own, valid until they are freed.
        var jobId: String? = nil
        var measLevel: MeasLevel = .raw
        var measReturn: MeasReturnType = .single
        /// How many times each circuit was run.
        var shots: UInt64 = 0
        var measurementCount: Int = 0

        static func read(_ native: CQrace.QraceJobDataInfo) -> JobDataInfo {
            var value = JobDataInfo()
            value.jobId = readText(native.job_id)
            value.measLevel = MeasLevel.read(native.meas_level)
            value.measReturn = MeasReturnType.read(native.meas_return)
            value.shots = native.shots
            value.measurementCount = native.measurement_count
            return value
        }
    }

    /// One measurement of a circuit.
    struct Measurement: Equatable {
        /// The place of the circuit in the job, from 0.
        var circuit: Int = 0
        /// The number that the backend's owners know the qubit by, as 12 of `q12`.
        var qubit: Int64 = 0
        /// The bit of the circuit that it was measured into.
        var clbit: Int = 0
        /// At `QRACE_MEAS_RAW`, the frequency that the signal is still at, in Hz; 0 at the others.
        var frequency: Double = 0
        /// At `QRACE_MEAS_RAW`, the seconds from where the phase of that frequency is zero to the
        /// first point; 0 at the others.
        var start: Double = 0

        static func read(_ native: CQrace.QraceMeasurement) -> Measurement {
            var value = Measurement()
            value.circuit = native.circuit
            value.qubit = native.qubit
            value.clbit = native.clbit
            value.frequency = native.frequency
            value.start = native.start
            return value
        }
    }

    /// One Pauli string of an observable, and the number it is multiplied by.
    struct PauliTerm: Equatable {
        /// Zero-terminated text the observable owns, valid until the observable is freed.
        var label: String? = nil
        var coefficient: Double = 0

        static func read(_ native: CQrace.QracePauliTerm) -> PauliTerm {
            var value = PauliTerm()
            value.label = readText(native.label)
            value.coefficient = native.coefficient
            return value
        }
    }

    /// Qubits or bits declared under one name.
    struct Register: Equatable {
        /// Zero-terminated text the circuit owns, valid until the circuit is freed.
        var name: String? = nil
        var size: Int = 0
        /// Whether it is declared with a size, as `qubit[2] q;`, so that its members are `q[0]` and
        /// `q[1]`. One declared without, as `qubit q;`, is `q`.
        var isIndexed: Bool = false

        static func read(_ native: CQrace.QraceRegister) -> Register {
            var value = Register()
            value.name = readText(native.name)
            value.size = native.size
            value.isIndexed = native.is_indexed
            return value
        }
    }

}
