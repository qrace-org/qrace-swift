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

// Tunes a qubit of a chip on qrace-control's twin, and prints what each node found. It is run in the folder of a test
// chip, Examples/data/two_transmons.

import QraceTuner

import struct QraceControl.Chip
import class QraceControl.Twin
import struct QraceControl.TwinOptions
import struct QraceControl.Wiring

/// Prints what a node found of the qubit, or why it is not calibrated, once it has run.
@Sendable
func printProgress(_ progress: TuneProgress) {
    guard let run = progress.run else {
        return
    }
    for fits in run.fits.values {
        for (name, fit) in fits {
            print("\(run.node): \(name) = \(fit.value)")
        }
    }
    for (qubit, error) in run.failures {
        print("\(run.node) failed for \(qubit): \(error.message)")
    }
}

let twin = try Twin(
    chip: Chip(contentsOfFile: "chip.toml"),
    wiring: Wiring(contentsOfFile: "wiring.toml"),
    options: TwinOptions(cluster: "cluster0")
)
defer { twin.stop() }

let session = try await Session(
    qubits: ["q06"],
    deviceConfig: DeviceConfig(contentsOfFile: "device_config.toml"),
    hardwareConfig: HardwareConfig(contentsOfFile: "hardware.json"),
    clusters: ["cluster0": twin.clusterAddress],
    nodeConfig: NodeConfig(contentsOfFile: "node_config.toml")
)
defer { session.close() }
_ = try await session.tune("rabi_oscillations", onProgress: printProgress)
print(try await session.getDeviceFile())
