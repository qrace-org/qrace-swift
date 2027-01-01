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

// Builds a Bell pair, draws it, runs it and writes it as OpenQASM 3.

import Qrace

var circuit = try QuantumCircuit(2, 2)
try circuit.h(0)
try circuit.cx(0, 1)
try circuit.measure([0, 1], [0, 1])

print(try circuit.draw())

let result = try await simulate(circuit, options: SimulationOptions(shots: 1000, seed: 7))
for (bits, count) in result.getCounts().sorted(by: <) {
    print("\(bits): \(count)")
}

print(circuit.toQASM(), terminator: "")
