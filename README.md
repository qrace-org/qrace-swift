# qrace for Swift

Quantum circuits, the control of a quantum computer's instruments, its calibration, and a cloud to share it, in Swift.

| Product | For |
| --- | --- |
| `Qrace` | [Circuits](https://qrace-org.github.io/qrace/latest/sdk/reference/swift.html): built, drawn, simulated and fitted to a device |
| `QraceControl` | [Pulses](https://qrace-org.github.io/qrace/latest/control/reference/swift.html): programs on Qblox instruments, or on a simulated chip |
| `QraceTuner` | [Calibration](https://qrace-org.github.io/qrace/latest/tuner/reference/swift.html) of qubits, readout and couplers |
| `QraceCloud` | [A cloud](https://qrace-org.github.io/qrace/latest/cloud/languages.html): its devices, bookings, projects and jobs |

Add the package to your `Package.swift`, and the products that you use to your target:

```swift
.package(url: "https://github.com/qrace-org/qrace-swift", exact: "2027.1.0-rc.5")
```

```swift
.product(name: "Qrace", package: "qrace-swift")
```

A first program:

```swift
import Qrace

var circuit = try QuantumCircuit(2, 2)
try circuit.h(0)
try circuit.cx(0, 1)
try circuit.measure([0, 1], [0, 1])
print(try circuit.draw())

let result = try await simulate(circuit, options: SimulationOptions(shots: 1000))
for (bits, count) in result.getCounts().sorted(by: <) {
    print("\(bits): \(count)")
}
```

It needs Swift 6.2 or later, on Linux with glibc 2.34 or later (x86_64 or arm64) or on macOS 14 or later (arm64).

This repository is written by the releases of [qrace](https://github.com/qrace-org/qrace), where the sources, the issues and the
changes are.
