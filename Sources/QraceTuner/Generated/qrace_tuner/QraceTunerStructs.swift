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
// Generated from the abi.json of qrace_tuner by qrace-control-bindgen. Do not edit.

import CQraceTuner

extension QraceTunerLayer {
    /// What a sweep steps through. Its pointers are valid until what holds the dataset is freed.
    struct Axis: Equatable {
        var name: String? = nil
        var values: [Double] = []
        /// Its attributes, a JSON object.
        var attributes: String? = nil

        static func read(_ native: CQraceTuner.QraceTunerAxis) -> Axis {
            var value = Axis()
            value.name = readText(native.name)
            value.values = readArray(native.values, native.length)
            value.attributes = readText(native.attributes)
            return value
        }
    }

    /// A node of a tune starting, for its elements, measured, or ending. Its pointers are valid until the tune's next event is
    /// asked for.
    struct Event: Equatable {
        var kind: EventKind = .started
        var node: String? = nil
        /// The qubits or couplers the node runs for, or ran for.
        var elements: [String?] = []

        static func read(_ native: CQraceTuner.QraceTunerEvent) -> Event {
            var value = Event()
            value.kind = EventKind.read(native.kind)
            value.node = readText(native.node)
            value.elements = readArray(native.elements, native.element_count).map { readText($0) }
            return value
        }
    }

    /// A value an analysis found, with its standard error if the fit gives one. `name` is valid until what holds
    /// it is freed.
    struct Fit: Equatable {
        var name: String? = nil
        var value: Double = 0
        /// The standard error, if `has_error`.
        var error: Double = 0
        var hasError: Bool = false

        static func read(_ native: CQraceTuner.QraceTunerFit) -> Fit {
            var value = Fit()
            value.name = readText(native.name)
            value.value = native.value
            value.error = native.error
            value.hasError = native.has_error
            return value
        }
    }

    /// One element of a run: `QRACE_TUNER_OK` with a null `message`, or the status and the message of why it is not
    /// calibrated. Its pointers are valid until the run is freed.
    struct Outcome: Equatable {
        var element: String? = nil
        var status: Status = .ok
        var message: String? = nil

        static func read(_ native: CQraceTuner.QraceTunerOutcome) -> Outcome {
            var value = Outcome()
            value.element = readText(native.element)
            value.status = Status.read(native.status)
            value.message = readText(native.message)
            return value
        }
    }

    /// What was measured over the axes it names, in C order, the last axis varying fastest: `length` is the
    /// product of their lengths. `imaginary` is null for a real variable. Its pointers are valid until what
    /// holds the dataset is freed.
    struct Variable: Equatable {
        var name: String? = nil
        var axes: [String?] = []
        var real: [Double] = []
        var imaginary: [Double] = []
        /// Its attributes, a JSON object.
        var attributes: String? = nil

        static func read(_ native: CQraceTuner.QraceTunerVariable) -> Variable {
            var value = Variable()
            value.name = readText(native.name)
            value.axes = readArray(native.axes, native.axis_count).map { readText($0) }
            value.real = readArray(native.real, native.length)
            value.imaginary = readArray(native.imaginary, native.length)
            value.attributes = readText(native.attributes)
            return value
        }
    }

}
