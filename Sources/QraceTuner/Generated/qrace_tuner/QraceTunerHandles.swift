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
    /// What a node measured: its axes and variables by name, and what it was run with.
    final class Dataset {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_dataset_free(pointer)
        }
    }

    /// tergite-tuner's `device_config.toml`, checked.
    final class DeviceConfig {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_device_config_free(pointer)
        }
    }

    /// The device state, as tergite-tuner's `results.json`: each element's values, and its status per node.
    final class DeviceState {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_device_state_free(pointer)
        }
    }

    /// The values an analysis found of one element, by name.
    final class Fits {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_fits_free(pointer)
        }
    }

    /// A qblox-scheduler hardware configuration, checked as qrace-control checks it.
    final class HardwareConfig {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_hardware_config_free(pointer)
        }
    }

    /// How far a session may go, checked.
    final class Limits {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_limits_free(pointer)
        }
    }

    /// A node of the caller's, checked.
    final class Node {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_node_free(pointer)
        }
    }

    /// tergite-tuner's `node_config.toml`, checked.
    final class NodeConfig {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_node_config_free(pointer)
        }
    }

    /// What a node found of each element, and what it measured, from `qrace_tuner_run_node` or a tune.
    final class Run {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_run_free(pointer)
        }
    }

    /// A calibration session: the device state, and the clusters it opened.
    final class Session {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_close(pointer)
        }
    }

    /// What a session is opened with: the qubits, the configurations, and where the instruments are. It is set up
    /// by one thread at a time.
    final class SessionConfig {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_session_config_free(pointer)
        }
    }

    /// tergite-tuner's `spi_config.toml`, checked.
    final class SpiConfig {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_spi_config_free(pointer)
        }
    }

    /// A tune of a session, or nodes of it run in order, as it goes from event to event. It is used by one thread at a
    /// time.
    final class Tune {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_tuner_tune_free(pointer)
        }
    }

}
