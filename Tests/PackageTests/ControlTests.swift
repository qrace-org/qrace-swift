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

import Foundation
import QraceControl
import Testing

@Test func programRunsOnTwin() async throws {
    let folder = Examples.getPath("data/twin")
    let program = try String(contentsOfFile: folder + "/bell.qasm", encoding: .utf8)
    let compiled = try compile(
        program,
        device: DeviceConfig(contentsOfFile: folder + "/device.json"),
        hardware: HardwareConfig(contentsOfFile: folder + "/hardware.json"),
        options: CompileOptions(repetitions: 100)
    )
    let twin = try Twin(
        chip: Chip(contentsOfFile: folder + "/chip.toml"),
        wiring: Wiring(contentsOfFile: folder + "/wiring.toml")
    )
    defer { twin.stop() }

    let cluster = try await Cluster.connect(to: twin.clusterAddress)
    let results = try await cluster.run(#require(compiled.clusters["cluster"]))

    #expect(Set(results.keys) == ["c[0]", "c[1]"])
    #expect(results["c[0]"]?.repetitions == 100)
}
