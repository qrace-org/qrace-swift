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
    /// Whether a booking stays.
    enum BookingStatus: Int {
        /// An administrator is to approve it. It keeps its time meanwhile, and is cancelled if nobody
        /// has done so when it starts.
        case pending = 0
        case approved = 1

        static func read(_ native: CQrace.QraceBookingStatus) -> BookingStatus {
            guard let value = BookingStatus(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no BookingStatus: it is of another version")
            }
            return value
        }

        var native: CQrace.QraceBookingStatus {
            CQrace.QraceBookingStatus(rawValue: numericCast(rawValue))
        }
    }

    /// Which qubits a layer of an ansatz ties together, each pair with a `cx`.
    enum Entanglement: Int {
        /// Each qubit with the next, the last pair first. It gives the same as
        /// `QRACE_ENTANGLEMENT_FULL`, with fewer gates.
        case reverseLinear = 0
        /// Each qubit with the next, the first pair first.
        case linear = 1
        /// The last qubit with the first, and then as `QRACE_ENTANGLEMENT_LINEAR`.
        case circular = 2
        /// Each qubit with every one after it.
        case full = 3

        static func read(_ native: CQrace.QraceEntanglement) -> Entanglement {
            guard let value = Entanglement(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no Entanglement: it is of another version")
            }
            return value
        }

        var native: CQrace.QraceEntanglement {
            CQrace.QraceEntanglement(rawValue: numericCast(rawValue))
        }
    }

    /// How far a job is.
    enum JobStatus: Int {
        /// It waits for its turn.
        case queued = 0
        case running = 1
        /// It ran, and what it measured can be read.
        case done = 2
        case cancelled = 3
        case failed = 4

        static func read(_ native: CQrace.QraceJobStatus) -> JobStatus {
            guard let value = JobStatus(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no JobStatus: it is of another version")
            }
            return value
        }

        var native: CQrace.QraceJobStatus {
            CQrace.QraceJobStatus(rawValue: numericCast(rawValue))
        }
    }

    /// How far a backend works out what it measures, as Qiskit names and numbers it.
    enum MeasLevel: Int {
        /// The signal itself, a complex number for each nanosecond of the readout.
        case raw = 0
        /// The signal of a readout as one point in the IQ plane.
        case kerneled = 1
        /// Whether each point is a 0 or a 1.
        case classified = 2

        static func read(_ native: CQrace.QraceMeasLevel) -> MeasLevel {
            guard let value = MeasLevel(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no MeasLevel: it is of another version")
            }
            return value
        }

        var native: CQrace.QraceMeasLevel {
            CQrace.QraceMeasLevel(rawValue: numericCast(rawValue))
        }
    }

    /// Whether a backend sends each shot or their mean.
    enum MeasReturnType: Int {
        /// Each shot.
        case single = 0
        /// The mean of the shots.
        case average = 1

        static func read(_ native: CQrace.QraceMeasReturnType) -> MeasReturnType {
            guard let value = MeasReturnType(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no MeasReturnType: it is of another version")
            }
            return value
        }

        var native: CQrace.QraceMeasReturnType {
            CQrace.QraceMeasReturnType(rawValue: numericCast(rawValue))
        }
    }

    /// Where a request is.
    enum RequestStatus: Int {
        /// Nobody has decided on it yet.
        case pending = 0
        case granted = 1
        case declined = 2
        /// The one who asked took it back.
        case withdrawn = 3

        static func read(_ native: CQrace.QraceRequestStatus) -> RequestStatus {
            guard let value = RequestStatus(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no RequestStatus: it is of another version")
            }
            return value
        }

        var native: CQrace.QraceRequestStatus {
            CQrace.QraceRequestStatus(rawValue: numericCast(rawValue))
        }
    }

    /// What a call came to. Anything but `QRACE_OK` is a failure.
    ///
    /// The numbers are those of qrace-control's `QraceControlStatus`, which has more of them: qrace has no
    /// instrument to fail.
    enum Status: Int {
        case ok = 0
        /// A server could not be reached, or the connection broke.
        case connectionError = 1
        /// A server did not answer in time.
        case timeout = 2
        /// A server or a quantum computer reported a failure of its own, such as a job that failed.
        case backendError = 4
        /// What is asked is not supported: a statement that is not simulated yet, or a circuit of
        /// more qubits than fit in memory.
        case unsupported = 5
        /// The caller passed a value that cannot be used.
        case invalidInput = 6
        /// A fault in qrace itself.
        case internalError = 7

        static func read(_ native: Int32) -> Status {
            guard let value = Status(rawValue: Int(native)) else {
                fatalError("the library gave \(native), which is no Status: it is of another version")
            }
            return value
        }
    }

    /// What runs in a booking.
    enum TaskType: Int {
        /// The jobs of those whom it is for, and those of others while they are idle.
        case ordinary = 0
        /// Calibrations by those whom it is for. Nothing of others runs in such a booking.
        case calibration = 1

        static func read(_ native: CQrace.QraceTaskType) -> TaskType {
            guard let value = TaskType(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no TaskType: it is of another version")
            }
            return value
        }

        var native: CQrace.QraceTaskType {
            CQrace.QraceTaskType(rawValue: numericCast(rawValue))
        }
    }

    /// The page a drawing is made for.
    enum Theme: Int {
        /// Dark lines on white.
        case light = 0
        /// Light lines on near black.
        case dark = 1

        static func read(_ native: CQrace.QraceTheme) -> Theme {
            guard let value = Theme(rawValue: Int(native.rawValue)) else {
                fatalError("the library gave \(native.rawValue), which is no Theme: it is of another version")
            }
            return value
        }

        var native: CQrace.QraceTheme {
            CQrace.QraceTheme(rawValue: numericCast(rawValue))
        }
    }

}
