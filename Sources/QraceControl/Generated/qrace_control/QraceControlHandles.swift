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
    /// What a sequencer acquired, by name, from `qrace_control_qblox_get_acquisitions`.
    final class Acquisitions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_acquisitions_free(pointer)
        }
    }

    /// A channel map a cluster answered with, from `qrace_control_qblox_get_channel_map`.
    final class Channels {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_channels_free(pointer)
        }
    }

    /// What one cluster runs.
    final class ClusterInstructions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_cluster_instructions_free(pointer)
        }
    }

    /// The instructions of each cluster, by name, and the settings of the instruments outside them.
    final class CompiledInstructions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_compiled_instructions_free(pointer)
        }
    }

    /// What an OpenQASM 3 program is given when it is converted: the values of its inputs, the files
    /// it includes, how long `1dt` is and the device whose gates are timed.
    final class ConversionOptions {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_conversion_options_free(pointer)
        }
    }

    /// A qblox-scheduler device configuration, checked.
    final class DeviceConfig {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_device_config_free(pointer)
        }
    }

    /// A qblox-scheduler hardware configuration, checked.
    final class HardwareConfig {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_hardware_config_free(pointer)
        }
    }

    /// The numbers `qrace_control_qblox_join_bits` made.
    final class Numbers {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_numbers_free(pointer)
        }
    }

    /// An operation of a schedule, checked.
    final class Operation {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_operation_free(pointer)
        }
    }

    /// The outputs of a program, by name, from `qrace_control_compute_outputs`.
    final class Outputs {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_outputs_free(pointer)
        }
    }

    /// An open connection to a Qblox cluster. Use it from one thread at a time.
    final class QbloxCluster {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_qblox_close(pointer)
        }
    }

    /// What stops the ramps of an SPI rack, and tells whether one is under way. It may be used
    /// from any thread, also while another uses the rack, and after the rack is closed.
    final class RampControl {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_ramp_control_free(pointer)
        }
    }

    /// What a run measured, by acquisition label, from `qrace_control_qblox_get_results`.
    final class Results {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_results_free(pointer)
        }
    }

    /// What stops the run of a cluster. It may be used from any thread, also while another uses the
    /// cluster, and after the cluster is closed.
    final class RunControl {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_run_control_free(pointer)
        }
    }

    /// A schedule of gates and pulse-level operations, checked.
    final class Schedule {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_schedule_free(pointer)
        }
    }

    /// A schedule being built: operations are added to it one by one.
    final class ScheduleBuilder {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_schedule_builder_free(pointer)
        }
    }

    /// What one sequencer runs, checked.
    final class Sequence {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_sequence_free(pointer)
        }
    }

    /// What a sequencer answered, from `qrace_control_qblox_get_sequencer_status`.
    final class SequencerReport {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_sequencer_report_free(pointer)
        }
    }

    /// An open connection to an SPI rack. It is used by one thread at a time.
    final class SpiRack {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_spi_rack_close(pointer)
        }
    }

    /// A schedule whose operations each have a time, checked.
    final class TimedSchedule {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_control_timed_schedule_free(pointer)
        }
    }

}
