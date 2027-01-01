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

import QraceTuner
import Testing

import struct QraceControl.Chip
import class QraceControl.Twin
import struct QraceControl.TwinOptions
import struct QraceControl.Wiring

@Test func resonatorIsFoundOnTwin() async throws {
    let folder = Examples.getPath("data/two_transmons")
    let twin = try Twin(
        chip: Chip(contentsOfFile: folder + "/chip.toml"),
        wiring: Wiring(contentsOfFile: folder + "/wiring.toml"),
        options: TwinOptions(cluster: "cluster0")
    )
    defer { twin.stop() }
    let session = try await Session(
        qubits: ["q06"],
        deviceConfig: DeviceConfig(contentsOfFile: folder + "/device_config.toml"),
        hardwareConfig: HardwareConfig(contentsOfFile: folder + "/hardware.json"),
        clusters: ["cluster0": twin.clusterAddress],
        nodeConfig: NodeConfig(contentsOfFile: folder + "/node_config.toml")
    )
    defer { session.close() }

    let run = try await session.runNode("resonator_spectroscopy")

    #expect(run.fits["q06"]?["frequency"] != nil)
}
