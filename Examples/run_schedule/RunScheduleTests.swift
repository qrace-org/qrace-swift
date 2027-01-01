// This code is part of qrace.
//
// (C) Copyright Chalmers Next Labs AB 2027
//
// This code is licensed under the Apache License, Version 2.0. You may
// obtain a copy of this license in the LICENSE file in the root directory
// of this source tree or at http://www.apache.org/licenses/LICENSE-2.0.
//
// Any modifications or derivative works of this code must retain this
// copyright notice, and modified files need to carry a notice indicating
// that they have been altered from the originals.

import TestUtils
import Testing

@Test func scheduleRunsOnCluster() throws {
    let twin = try startTwin()
    defer { twin.stop() }
    let output = try run(
        "run_schedule", twin.clusterAddress, "gates.json", "hardware_config.json", "device_config.yaml",
        in: "data/cluster")
    #expect(output.contains("q0: "))
}
