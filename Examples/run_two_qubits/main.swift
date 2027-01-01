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



// Sets the flux bias of each qubit on an SPI rack, then runs an OpenQASM 3 program on a cluster and counts what
// each bit measured.
//
//     run_two_qubits ADDRESS PORT S4G PROGRAM DEVICE HARDWARE CURRENT...
//
// The arguments are the address of the cluster, the serial port of the rack, the address of its S4g module, the
// three files, such as the two_qubits ones of Examples/data/cluster, and a current in amperes for
// each DAC of the module from 0 up: the bias of the flux line of each qubit.

import Foundation
import QraceControl

let shots = 1024
// A flux bias goes to its value at 10 mA a second, in steps of 0.1 mA.
let ramp = Ramp(rate: 10e-3, maxStep: 0.1e-3)

/// Ramps each DAC of an S4g to its current. If one cannot be set, those before it are ramped back to what they
/// were.
func setBiases(port: String, address: Int, currents: [Double]) async throws {
    let rack = try await SpiRack.connect(to: port)
    try await rack.addSpiModule(address, .s4g)
    var previous: [Double] = []
    do {
        for (dac, current) in currents.enumerated() {
            try await rack.setRamp(module: address, dac: dac, ramp)
            previous.append(try await rack.getCurrent(module: address, dac: dac))
            try await rack.setCurrent(module: address, dac: dac, to: current)
        }
    } catch {
        for (dac, current) in previous.enumerated() {
            try await rack.setCurrent(module: address, dac: dac, to: current)
        }
        throw error
    }
    for dac in currents.indices {
        print("flux bias \(dac): \(try await rack.getCurrent(module: address, dac: dac)) A")
    }
    await rack.close()
}

let arguments = Array(CommandLine.arguments.dropFirst())
let currents = arguments.dropFirst(6).compactMap(Double.init)
guard (7...10).contains(arguments.count), currents.count == arguments.count - 6, let address = Int(arguments[2])
else {
    print("usage: run_two_qubits ADDRESS PORT S4G PROGRAM DEVICE HARDWARE CURRENT...")
    exit(64)
}

// Compile first: a program that cannot run changes no bias.
let compiled = try compile(
    String(contentsOfFile: arguments[3], encoding: .utf8),
    device: DeviceConfig(contentsOfFile: arguments[4]),
    hardware: HardwareConfig(contentsOfFile: arguments[5]),
    options: CompileOptions(repetitions: shots)
)
guard compiled.clusters.count == 1, let (name, instructions) = compiled.clusters.first else {
    print("this example runs a program that uses exactly one cluster")
    exit(1)
}

// Reach the cluster next: one that is not there changes no bias either.
let cluster = try await Cluster.connect(to: arguments[0])
try await setBiases(port: arguments[1], address: address, currents: currents)
print("\(shots) shots on \(name)")
for (label, result) in try await cluster.run(instructions).sorted(by: { $0.key < $1.key }) {
    guard case .thresholded(let bits) = result.values else {
        print("\(label): not a bit")
        continue
    }
    let zeros = bits.count { $0 == 0 }
    let ones = bits.count { $0 == 1 }
    print("\(label): \(zeros) zeros, \(ones) ones, \(bits.count - zeros - ones) not measured")
}
