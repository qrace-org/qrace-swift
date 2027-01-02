<!-- Made from qrace-sdk/docs/src/running-on-hardware.md of qrace by its releases: change it there. -->

# Running on hardware

This page is for a program on the computer that has the instruments. A quantum computer behind a server is sent
[a job](running-on-a-backend.md).

A circuit is an OpenQASM 3 program, and [qrace-control](https://github.com/qrace-org/qrace/tree/v2027.1.10/qrace-control) runs one on a
Qblox cluster, or on its [twin](https://qrace-org.github.io/qrace/latest/control/reference/twin.html),
which simulates the chip and the instruments on this computer. Four steps take a circuit there and back.

And in Swift:

```swift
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
```


The counts have the keys that [a simulation](https://qrace-org.github.io/qrace/latest/sdk/reference/simulator.html#counts) has, so the two are compared as they are.

[The example chip](../Examples/data/twin) has two qubits, with its wiring, its device configuration and its hardware
configuration. On its twin, a Bell pair of 500 shots gives `00` and `11`, but for a few shots, in about a second.

- **Qubits are reset first.** A cluster repeats a program without resetting anything. `transpile` starts a circuit
  with a `reset` of the qubits it uses, unless [told not to](https://qrace-org.github.io/qrace/latest/sdk/reference/transpiler.html#options). Each needs its
  `reset.duration` in the device configuration.
- **Readout needs a threshold.** A measurement is a 0 or a 1 by `measure.acq_rotation` and `measure.acq_threshold`
  of the device configuration.
- **A cluster has limits a simulation has not.** qrace-control's reference says which programs it
  [does not run](https://qrace-org.github.io/qrace/latest/control/reference/openqasm.html).
