# <img src="https://qrace-org.github.io/qrace/latest/logo.svg" width="40" align="absmiddle" alt=""> qrace for Swift

[![Tests](https://github.com/qrace-org/qrace-swift/actions/workflows/tests.yml/badge.svg?branch=main)](https://github.com/qrace-org/qrace-swift/actions/workflows/tests.yml?query=branch%3Amain)
[![Release](https://img.shields.io/github/v/release/qrace-org/qrace-swift)](https://github.com/qrace-org/qrace-swift/releases)
[![License](https://img.shields.io/github/license/qrace-org/qrace-swift)](./LICENSE)

Software for running a quantum computer, in Swift: build and simulate circuits, play them on Qblox instruments or on a simulated
chip, and calibrate the chip. It needs no Python, and no quantum computer to try it.

## Install

Add the package to your `Package.swift`, and the products that you use to your target:

```swift
.package(url: "https://github.com/qrace-org/qrace-swift", exact: "2027.1.10")
```

```swift
.product(name: "Qrace", package: "qrace-swift")
```

It needs Swift 6.2 or later, on Linux with glibc 2.34 or later (x86_64 or arm64) or on macOS 14 or later (arm64). Swift fetches
the C libraries with the package, so there is nothing else to install.

## Quick start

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

## Products

| Product | For | Documentation |
| --- | --- | --- |
| [`Qrace`](./Sources/QraceSDK) | Circuits: built, drawn, simulated and sent to a quantum computer | [Circuits](./docs/circuits.md) |
| [`QraceControl`](./Sources/QraceControl) | Pulses: programs on Qblox instruments, or on a simulated chip | [Pulses](./docs/control.md) |
| [`QraceTuner`](./Sources/QraceTuner) | Calibration of qubits, readout and couplers | [Calibration](./docs/tuner.md) |

## Documentation

- [Tutorial](./docs/tutorial.md): five small quantum programs, for those who never wrote one
- [Running on a backend](./docs/running-on-a-backend.md): send a circuit to a quantum computer that others use too
- [Running on hardware](./docs/running-on-hardware.md): run a circuit on your own instruments, or on a simulated chip
- [Examples](./Examples): programs to run and change
- [Changelog](./CHANGELOG.md)

What all languages have in common, such as the gates and the configuration files, is in
[the documentation of qrace](https://qrace-org.github.io/qrace/latest/).

## Examples

They are a package of their own, in `Examples`. From a clone of this repository:

```shell
swift run --package-path Examples bell
(cd Examples/data/twin && swift run --package-path ../.. run_on_twin)
(cd Examples/data/two_transmons && swift run --package-path ../.. tune_qubit)
```

| Example | What it does |
| --- | --- |
| [`bell`](./Examples/bell) | Entangles two qubits, and draws and simulates the circuit |
| [`run_on_twin`](./Examples/run_on_twin) | Runs the same circuit on a simulated chip |
| [`tune_qubit`](./Examples/tune_qubit) | Calibrates a qubit of a simulated chip |
| [`run_schedule`](./Examples/run_schedule), [`run_sequence`](./Examples/run_sequence) | Run a schedule or a sequence on a Qblox cluster |
| [`set_spi_rack`](./Examples/set_spi_rack), [`run_two_qubits`](./Examples/run_two_qubits) | Set a Qblox SPI rack, by itself and for a program |

## Versions

They are those of [qrace](https://github.com/qrace-org/qrace): `{year}.{month}.{patch}`.

## Contributing

Issues and questions are welcome [here](https://github.com/qrace-org/qrace-swift/issues).
[CONTRIBUTING.md](./CONTRIBUTING.md) says where a change to the code goes.

## License

[Apache License 2.0](./LICENSE). [NOTICE](./NOTICE) lists the software of others in the libraries, and
[CREDITS.md](./CREDITS.md) the people who made this.
