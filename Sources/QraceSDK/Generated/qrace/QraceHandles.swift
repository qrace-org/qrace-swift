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
    /// A quantum computer that a server knows.
    final class Backend {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_backend_free(pointer)
        }
    }

    /// The quantum computers a server knew when it was asked.
    final class Backends {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_backends_free(pointer)
        }
    }

    /// Whom a booking is for, and what runs in it.
    final class BookingOptions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_booking_options_free(pointer)
        }
    }

    /// The bookings a quantum computer had when it was asked.
    final class Bookings {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_bookings_free(pointer)
        }
    }

    /// Circuits to be sent as one job.
    final class Circuits {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_circuits_free(pointer)
        }
    }

    /// A count for each key, in the order of the keys as text: how many shots measured each value
    /// of the bits, or how many of each operation a circuit has.
    final class Counts {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_counts_free(pointer)
        }
    }

    /// How a circuit is drawn.
    ///
    /// Each option is set by a function of its own, so that an option added later is one more
    /// function, and a caller of the ones there are is not changed.
    final class DrawOptions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_draw_options_free(pointer)
        }
    }

    /// A circuit fitted to a device, and where its qubits are.
    final class FittedCircuit {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_fitted_circuit_free(pointer)
        }
    }

    /// How fast the value of an observable grows with each parameter of a circuit: a number a
    /// parameter.
    final class Gradient {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_gradient_free(pointer)
        }
    }

    /// How counts are drawn as SVG. Each option is set by a function of its own.
    final class HistogramOptions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_histogram_options_free(pointer)
        }
    }

    /// What several runs counted, each with its name, to be drawn in one chart.
    final class HistogramRuns {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_histogram_runs_free(pointer)
        }
    }

    /// The instructions of a circuit, or of one side of an `if`, in the order they are done.
    final class Instructions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_instructions_free(pointer)
        }
    }

    /// Circuits that were sent to a quantum computer.
    final class Job {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_job_free(pointer)
        }
    }

    /// All that a job measured, whatever its level: a point in the IQ plane of each shot, or the
    /// signal itself.
    final class JobData {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_job_data_free(pointer)
        }
    }

    /// What the circuits of a job measured.
    final class JobResult {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_job_result_free(pointer)
        }
    }

    /// How a circuit is drawn as LaTeX. Each option is set by a function of its own.
    final class LatexOptions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_latex_options_free(pointer)
        }
    }

    /// What each bit of a circuit was measured as in every shot, by the name of the bit.
    final class MeasuredBits {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_measured_bits_free(pointer)
        }
    }

    /// What some qubits of a state were measured as, and the state after that.
    final class MeasuredState {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_measured_state_free(pointer)
        }
    }

    /// How noisy the qubits of a simulation are. Each kind of noise is set by a function of its
    /// own.
    ///
    /// A chance is from 0 to 1. What is set is checked when a circuit is simulated with it.
    final class NoiseModel {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_noise_model_free(pointer)
        }
    }

    /// The projects a user had when the cloud was asked.
    final class Projects {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_projects_free(pointer)
        }
    }

    /// A server that knows some quantum computers, and the token or the key it is asked with.
    final class Provider {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_provider_free(pointer)
        }
    }

    /// A quantum circuit: an OpenQASM 3 program, and what is added to it.
    ///
    /// A qubit is the number of its place among the qubits of the circuit, from 0, and a bit that
    /// of its place among the bits.
    final class QuantumCircuit {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_quantum_circuit_free(pointer)
        }
    }

    /// What a user had asked a cloud for when it was asked.
    final class Requests {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_requests_free(pointer)
        }
    }

    /// How the circuits of a job are run.
    final class RunOptions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_run_options_free(pointer)
        }
    }

    /// What is asked of a simulation.
    ///
    /// Each option is set by a function of its own, so that an option added later is one more
    /// function, and a caller of the ones there are is not changed.
    final class SimulationOptions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_simulation_options_free(pointer)
        }
    }

    /// What a simulation gives: its counts, and the shots and the seed it ran with.
    final class SimulationResult {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_simulation_result_free(pointer)
        }
    }

    /// A sum of Pauli strings, each with a number: `ZZ + 0.5 * XI`.
    ///
    /// A string has a letter a qubit, `I`, `X`, `Y` or `Z`, with qubit 0 last, as the bits of a
    /// count's key are and as Qiskit writes one.
    final class SparsePauliOp {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_sparse_pauli_op_free(pointer)
        }
    }

    /// The state of the qubits of a circuit: an amplitude for each value they can have.
    final class Statevector {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_statevector_free(pointer)
        }
    }

    /// How a circuit is drawn as SVG. Each option is set by a function of its own.
    final class SvgOptions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_svg_options_free(pointer)
        }
    }

    /// A device, as the transpiler sees it.
    final class Target {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_target_free(pointer)
        }
    }

    /// How a circuit is fitted to a device. Each option is set by a function of its own.
    final class TranspileOptions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_transpile_options_free(pointer)
        }
    }

}
