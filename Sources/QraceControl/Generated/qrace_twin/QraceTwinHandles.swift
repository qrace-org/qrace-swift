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
    /// A running twin: its cluster and SPI racks, until `qrace_twin_stop`.
    final class QraceControlTwin {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_twin_stop(pointer)
        }
    }

    /// A chip, checked: each value in its range, and its names matching.
    final class Chip {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_twin_chip_free(pointer)
        }
    }

    /// How the instruments are wired to a chip, checked as far as it can be without the chip and the
    /// cluster, which starting a twin checks.
    final class Wiring {
        let pointer: OpaquePointer?

        init(_ pointer: OpaquePointer?) {
            self.pointer = pointer
        }

        deinit {
            qrace_twin_wiring_free(pointer)
        }
    }

}
