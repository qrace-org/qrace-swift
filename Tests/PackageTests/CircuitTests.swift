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

import Qrace
import Testing

@Test func entangledQubitsAreMeasuredAlike() async throws {
    var circuit = try QuantumCircuit(2)
    try circuit.h(0)
    try circuit.cx(0, 1)
    try circuit.measureAll()

    let counts = try await simulate(circuit, options: SimulationOptions(shots: 1000)).getCounts()

    #expect(Set(counts.keys) == ["00", "11"])
}
