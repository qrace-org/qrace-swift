<!-- Made from qrace-tuner/docs/src/reference/swift.md of qrace by its releases: change it there. -->

# Calibration

The package calibrates the qubits and couplers of a chip, on real instruments or on their digital twin, and does what
[the session](https://qrace-org.github.io/qrace/latest/tuner/reference/session.html) does in Rust.

```swift
import QraceTuner

import struct QraceControl.Chip
import class QraceControl.Twin
import struct QraceControl.TwinOptions
import struct QraceControl.Wiring

let chip = try Chip(contentsOfFile: "chip.toml")
let wiring = try Wiring(contentsOfFile: "wiring.toml")
let twin = try Twin(chip: chip, wiring: wiring, options: TwinOptions(cluster: "cluster0"))
defer { twin.stop() }

let session = try await Session(
    qubits: ["q06"],
    deviceConfig: DeviceConfig(contentsOfFile: "device_config.toml"),
    hardwareConfig: HardwareConfig(contentsOfFile: "hardware.json"),
    clusters: ["cluster0": twin.clusterAddress],
    nodeConfig: NodeConfig(contentsOfFile: "node_config.toml")
)
defer { session.close() }
for run in try await session.tune("rabi_oscillations") {
    for (name, fit) in run.fits["q06"] ?? [:] {
        print("\(run.node): \(name) = \(fit.value)")
    }
}
print(try await session.getDeviceFile())  // the calibrated gates, for qrace-control
```

The files are in [`two_transmons`](../Examples/data/two_transmons). The twin is that of qrace-control's package, whose types are
imported one by one, as both packages have a `DeviceConfig` and a `HardwareConfig`. With real instruments, leave the twin
out and give the session the address of each cluster: `["cluster0": "192.168.0.2"]`.

## Install

[Installing](../README.md#install) has the `Package.swift` of a program that uses it. The products are `QraceTuner` and, for the twin, `QraceControl`.

It needs Swift 6.2 or later, on Linux with glibc 2.34 or later (x86_64 or arm64) or on macOS 14 or later (arm64).

## Open a session

`Session(qubits:deviceConfig:hardwareConfig:clusters:...)` connects to each cluster, by its name in the hardware
configuration. `close()` closes the connections, and so does letting go of the session.

`DeviceConfig`, `NodeConfig`, `HardwareConfig`, `SpiConfig`, `Limits` and `DeviceState` are each made with
`init(contentsOfFile:)`, read by the end of the file's name, or `init(json:)`, and have `toJSON()`. The hardware
configuration also reads YAML, with `init(yaml:)`, and the others TOML, with `init(toml:)`.

The other arguments may each be left out:

| Argument | What it is |
| --- | --- |
| `nodeConfig` | How each node is run, where its defaults do not do. |
| `couplers`, `spiConfig`, `spiPort` | The couplers to tune, the DAC that biases each, and the port of the SPI rack: a serial port, or `socket://HOST:PORT`. |
| `start` | The `DeviceState` of an earlier session, to start from. |
| `output` | The folder to write what is measured and found to. |
| `timeout` | How long a cluster may take to answer, and to run a program beyond how long it plays: a `Duration`, of 60 seconds if left out. |
| `dependencies` | The nodes that each node named here runs after, in place of its own. |
| `limits` | [How far the session may go](https://qrace-org.github.io/qrace/latest/tuner/reference/session.html#limits). |
| `nodes` | [Nodes of your own](#nodes-of-your-own), each of which runs after nodes of the tuner or nodes before it in the list. |

## Tune

What waits for an instrument is `async`, and holds up no other task.

| Swift | Does |
| --- | --- |
| `tune(_:onProgress:)` | Runs a node and those it depends on, for each element that is not calibrated for them yet. Gives a `NodeRun` for each that ran, in order. |
| `runNodes(_:onProgress:)` | Runs nodes in the order given, whatever they depend on. |
| `runNode(_:)` | Runs one node, calibrated or not, and gives its `NodeRun`. |
| `stop()` | Asks a tune to stop before its next node, and a coupler's node before its next current. The tune then throws a `TunerError` of the kind `.stopped`. |
| `getDeviceState()` | Gives what was found so far, to save with `toJSON()` or start a later session from. `toCalibrationSeed()` writes it as the seed file that qrace-runner starts from. |
| `getDeviceFile()` | Gives the calibrated gates as OpenPulse, for a program of qrace-control to include as `device.inc`. |

`onProgress` is a closure told as each node starts and as it ends. Its `TuneProgress` has the `node`, its `elements` and its
`run`, which is `nil` as it starts. The tune waits for the closure. What it throws stops the tune, once the
node that was told of last has run, as cancelling the task does with a `CancellationError`. While a tune runs, `close()`
stops it, and another call on the session than that and `stop()` is refused.

A `NodeRun` has the `node`, its `dataset`, the `fits` of each element it calibrated, and in `failures` a `TunerError` for
each it did not. A `Fit` is a `value` and its standard `error`, or `nil` if the fit gives none. A `Dataset` has its `axes`
and `variables` by name. The values of a `Variable` are in `real` and, for I and Q, their Q in `imaginary`, the last axis
varying fastest; `shape` is the length of each axis. Its `attributes`, and those of an axis and of the dataset, are the
text of a JSON object.

## Nodes of your own

`Node(text:program:analyse:)` takes [the text and the program of a node](https://qrace-org.github.io/qrace/latest/tuner/reference/own-nodes.html), not the names of files. `analyse` is for
a node whose text says `caller = true`, and is left out for another. It finds the fits, by name, of a qubit or coupler in what the
node measured, and what it throws is why that is not calibrated. Run from
`two_transmons`, this reads one that finds how far I swings:

```swift
import QraceTuner

let folder = "../nodes"
let node = try Node(
    text: String(contentsOfFile: "\(folder)/my_swing.toml", encoding: .utf8),
    program: String(contentsOfFile: "\(folder)/my_rabi.qasm", encoding: .utf8)
) { dataset, qubit in
    let values = dataset.variables["y\(qubit)"]!.real
    return ["swing": Fit(value: values.max()! - values.min()!)]
}
print(node.name)
```

## Without an instrument

`Dataset(contentsOfFolder:)` reads a dataset that a session with an `output` recorded, and `analyse(_:folder:element:)`
finds in it what the node would. This reads [one that was recorded](../Examples/data/resonator_spectroscopy)
on a chip, run from `two_transmons`:

```swift
import QraceTuner

let folder = "../resonator_spectroscopy/20240904-151511-375"
let fits = try await analyse("resonator_spectroscopy", folder: folder, element: "q06")
print(fits["frequency"]!.value)
```

## Errors

What the library refuses, and what fails on an instrument, is a `TunerError`. Its `message` says why, and its `kind`
which it is, as `.connection`, `.timeout`, `.invalidInput` or `.analysisFailed`. A file that cannot be opened is the error
of Foundation.
