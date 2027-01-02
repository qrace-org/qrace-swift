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

    /// A time in which a quantum computer runs the jobs of one user or one project.
    struct Booking: Equatable {
        /// Zero-terminated text the bookings own, valid until they are freed, as is the one below.
        var id: String? = nil
        /// Whose it is, or empty text: only they and administrators are told.
        var userId: String? = nil
        /// In seconds since 1970, in UTC, as is the one below.
        var startsAt: Double = 0
        var endsAt: Double = 0

        static func read(_ native: CQrace.QraceBooking) -> Booking {
            var value = Booking()
            value.id = readText(native.id)
            value.userId = readText(native.user_id)
            value.startsAt = native.starts_at
            value.endsAt = native.ends_at
            return value
        }
    }

    /// Whom a booking is for, and whether it stays.
    struct BookingDetails: Equatable {
        /// The project that it is for, or empty text: only its members and administrators are told.
        /// Zero-terminated text the bookings own, valid until they are freed.
        var projectId: String? = nil
        var status: BookingStatus = .pending

        static func read(_ native: CQrace.QraceBookingDetails) -> BookingDetails {
            var value = BookingDetails()
            value.projectId = readText(native.project_id)
            value.status = BookingStatus.read(native.status)
            return value
        }
    }

    /// What a quantum computer allows in a booking.
    struct BookingRules: Equatable {
        /// In seconds, as is the one below.
        var minLength: Double = 0
        var maxLength: Double = 0
        /// The bookings of one user that may start on a day, in UTC.
        var maxPerDay: UInt64 = 0
        /// How many seconds the user may run nothing before jobs of others are run meanwhile.
        var maxIdleTime: Double = 0
        /// How far ahead a booking may start, in days.
        var maxDaysAhead: UInt64 = 0

        static func read(_ native: CQrace.QraceBookingRules) -> BookingRules {
            var value = BookingRules()
            value.minLength = native.min_length
            value.maxLength = native.max_length
            value.maxPerDay = native.max_per_day
            value.maxIdleTime = native.max_idle_time
            value.maxDaysAhead = native.max_days_ahead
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

    /// A group of users with time on the backends of a cloud.
    struct Project: Equatable {
        /// Zero-terminated text the projects own, valid until they are freed, as are the two below.
        var id: String? = nil
        var name: String? = nil
        /// It may be empty text.
        var description: String? = nil
        /// Whether it is the one that a user has to themselves.
        var isPersonal: Bool = false
        /// Whether it may run jobs.
        var isActive: Bool = false
        /// Whether its jobs may have pulses of their own.
        var isPulseAllowed: Bool = false
        /// The seconds left on the backends, which its last job may have made negative.
        var qpuSeconds: Double = 0

        static func read(_ native: CQrace.QraceProject) -> Project {
            var value = Project()
            value.id = readText(native.id)
            value.name = readText(native.name)
            value.description = readText(native.description)
            value.isPersonal = native.is_personal
            value.isActive = native.is_active
            value.isPulseAllowed = native.is_pulse_allowed
            value.qpuSeconds = native.qpu_seconds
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

    /// What a user asked a cloud for, and what became of it.
    struct Request: Equatable {
        /// Zero-terminated text the requests own, valid until they are freed, as is each below.
        var id: String? = nil
        /// What it asks for, as the cloud names it: `time`, `new-project`, `pulses` or `membership`.
        var kind: String? = nil
        /// The name of the project it is about.
        var projectName: String? = nil
        /// The seconds that it asks for, or 0 if it is for something else.
        var qpuSeconds: Double = 0
        /// Why, as its user said.
        var reason: String? = nil
        var status: RequestStatus = .pending
        /// What the one who decided had to say, or empty text.
        var answer: String? = nil
        /// The seconds that it was granted, or 0.
        var grantedQpuSeconds: Double = 0
        /// In seconds since 1970, in UTC.
        var createdAt: Double = 0

        static func read(_ native: CQrace.QraceRequest) -> Request {
            var value = Request()
            value.id = readText(native.id)
            value.kind = readText(native.kind)
            value.projectName = readText(native.project_name)
            value.qpuSeconds = native.qpu_seconds
            value.reason = readText(native.reason)
            value.status = RequestStatus.read(native.status)
            value.answer = readText(native.answer)
            value.grantedQpuSeconds = native.granted_qpu_seconds
            value.createdAt = native.created_at
            return value
        }
    }

}
