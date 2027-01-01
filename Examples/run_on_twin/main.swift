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

// Runs a circuit of two qubits on the twin of a chip, as docs/running-on-hardware.md explains. It reads the files of the
// chip from the folder that it is run in, as Examples/data/twin is.

import Qrace
import QraceControl

var circuit = try QuantumCircuit(2, 2)
try circuit.h(0)
try circuit.cx(0, 1)
try circuit.measure([0, 1], [0, 1])

// 1. Fit the circuit to the device.
let target = try Target(deviceConfig: try String(contentsOfFile: "device.json", encoding: .utf8))
let fitted = try await transpile(circuit, target: target).circuit

// 2. Compile its program for the cluster.
let device = try DeviceConfig(contentsOfFile: "device.json")
let hardware = try HardwareConfig(contentsOfFile: "hardware.json")
let options = CompileOptions(repetitions: 500)
let compiled = try compile(fitted.toQASM(), device: device, hardware: hardware, options: options)

// 3. Run it. With a cluster, leave out the twin and connect to the address of the cluster.
let chip = try Chip(contentsOfFile: "chip.toml")
let wiring = try Wiring(contentsOfFile: "wiring.toml")
let twin = try Twin(chip: chip, wiring: wiring)
defer { twin.stop() }
let cluster = try await Cluster.connect(to: twin.clusterAddress)
let results = try await cluster.run(compiled.clusters["cluster"]!)

// 4. Count what each bit was measured as, shot by shot.
var measured: [String: [Double]] = [:]
for (bit, result) in results {
    if case .thresholded(let values) = result.values {
        measured[bit] = values
    }
}
for (value, count) in try getCountsOfShots(fitted, measured).sorted(by: <) {
    print("\(value): \(count)")
}
