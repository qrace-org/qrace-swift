<!-- Made from qrace-control/docs/src/reference/swift.md of qrace by its releases: change it there. -->

# Pulses

The package compiles OpenQASM 3 programs and schedules for a Qblox cluster and runs them, sets an SPI rack and starts a
[twin](https://qrace-org.github.io/qrace/latest/control/reference/twin.html). There are [examples](../Examples).

```swift
import Foundation
import QraceControl

let device = try DeviceConfig(contentsOfFile: "device.json")
let hardware = try HardwareConfig(contentsOfFile: "hardware.json")
let program = try String(contentsOfFile: "bell.qasm", encoding: .utf8)
let options = CompileOptions(repetitions: 100)
let compiled = try compile(program, device: device, hardware: hardware, options: options)

let chip = try Chip(contentsOfFile: "chip.toml")
let wiring = try Wiring(contentsOfFile: "wiring.toml")
let twin = try Twin(chip: chip, wiring: wiring)
defer { twin.stop() }
let cluster = try await Cluster.connect(to: twin.clusterAddress)
let results = try await cluster.run(compiled.clusters["cluster"]!)
if case .thresholded(let bits) = results["c[0]"]!.values {
    print(bits)  // a 0 or a 1 for each repetition
}
```

The files are in [the example chip](../Examples/data/twin). For a cluster in the laboratory, leave out
the twin and connect to the address of the cluster: `Cluster.connect(to: "192.168.0.2")`.

## Install

[Installing](../README.md#install) has the `Package.swift` of a program that uses it. The product is `QraceControl`.

It needs Swift 6.2 or later, on Linux with glibc 2.34 or later (x86_64 or arm64) or on macOS 14 or later (arm64).

## Compile a program

| Swift | Gives |
| --- | --- |
| `compile(_:device:hardware:options:)` | A `CompiledInstructions`: `clusters`, the `ClusterInstructions` of each cluster by name, and `generic`, what to set the local oscillators outside the clusters to, by name, as `lo0.frequency`. |
| `convertToSchedule(_:options:device:)` | The `Schedule` of gates a program is, run `repetitions` times. The `device` is for a `durationof` or a `stretch` of gates. |
| `inspectProgram(_:includes:)` | A `ProgramSummary` of what a program declares, without converting it. |
| `DeviceConfig`, `HardwareConfig` | The [device](https://qrace-org.github.io/qrace/latest/control/reference/device-configuration.html) and the hardware configuration. Each is made with `init(contentsOfFile:)`, read by the end of its name, `.json`, `.yaml` or `.yml`; `init(json:)`; or `init(yaml:)`; and has `toJSON()`. |
| `ClusterInstructions` | What one cluster does. `toJSON()` and `init(json:)` take it to another process. |

All of them are `Sendable`: several tasks may use one. The `CompileOptions` may each be left out:

| Option | What it is |
| --- | --- |
| `repetitions` | How many times the program is run: once if left out. |
| `inputs` | The value of each [`input`](https://qrace-org.github.io/qrace/latest/control/reference/openqasm.html#inputs), by name: `true`, `3`, `0.5`, or an `Input` of a variable or an array, as `Input([0.1, 0.2])`. A duration is in seconds. |
| `includes` | The text of each [file it includes](https://qrace-org.github.io/qrace/latest/control/reference/openqasm.html#included-files), by name. |
| `timeStep` | How long [`1dt`](https://qrace-org.github.io/qrace/latest/control/reference/openqasm.html#the-unit-dt) is, in seconds. |
| `maxOperations` | The most operations the program may come to, those inside loops counted once. |
| `loopStrategy` | `.unrolled` writes every `for` out, pass after pass; left out, one the instrument can loop over is a loop. |

An array of several dimensions is an `Input` of its values, row by row, and its dimensions:
`Input([7.0, 1.0, 2.0, 7.0], dimensions: [2, 2])`.

```swift
import QraceControl

let program = """
    include "stdgates.inc";
    input angle theta;
    qubit q;
    rx(theta) q;
    bit c = measure q;
    """
let device = try DeviceConfig(contentsOfFile: "device.json")
let hardware = try HardwareConfig(contentsOfFile: "hardware.json")
let options = CompileOptions(inputs: ["theta": Input(Double.pi / 2)])

let compiled = try compile(program, device: device, hardware: hardware, options: options)
print(compiled.clusters.keys)
```

## Run it on a cluster

A `Cluster` is an actor: its calls are awaited, and done one after the other from whichever tasks they come. It waits
for the instrument on a thread of its own, so no other task is held up. A timeout is a `Duration`, and 10 seconds if
left out.

| Swift | Gives |
| --- | --- |
| `Cluster.connect(to:timeout:)` | A `Cluster`. The timeout is for the connection, and for each answer after it. |
| `getIdentity()` | An `Identity`: `manufacturer`, `model`, and `serial` and `firmwareVersion`, `nil` if the cluster does not say them. |
| `getModules()` | Each `ClusterModule` by its slot: `slot`, `model` and `isRF`. |
| `prepare(_:)`, `start(_:)` | Nothing. Sets the cluster up, and starts all its sequencers together. |
| `waitUntilDone(_:timeout:)` | Nothing, once every sequencer has stopped. |
| `stopRun()` | Nothing, at once. Stops the run that is waited for: see [Stopping a run](https://qrace-org.github.io/qrace/latest/control/reference/qblox-compiler.html#stopping-a-run). |
| `getResults(_:)` | The [results](#results). |
| `run(_:timeout:)` | The results, after the four steps above with no other call between them. The timeout is that of `waitUntilDone`. |
| `close()` | Nothing. Closes the connection, once the calls before it are done. A call after it is an [error](#errors) of the kind `.connection`. It is closed too when nothing holds the cluster any more. |

Cancelling a task does not stop a call that it has made: the call ends when the cluster is done, or at its timeout.

## Results

The results are by the label of an acquisition, `c` for a bit and `c[0]` for one of a register. Each is an
`AcquisitionResult`, with the `acquisitionProtocol` it was acquired with, the `binMode`, the `repetitions` its values
hold and the `values`, an enum:

| Case | Has |
| --- | --- |
| `.thresholded` | A 0 or a 1 for each repetition, or the fraction that were 1 if they were averaged |
| `.iq` | Points of the IQ plane, each an `IQPoint` of `i` and `q` |
| `.counts` | Counts of triggers |
| `.distribution` | For each `count` of triggers there was, how many repetitions had it, its `occurrences` |
| `.times` | Times, in nanoseconds |
| `.timeTraces` | For each window, the times of its triggers, in nanoseconds |

A value that nothing was acquired for is NaN. See [Results](https://qrace-org.github.io/qrace/latest/control/reference/qblox-compiler.html#results).

## Outputs

| Swift | Gives |
| --- | --- |
| `computeOutputs(_:results:repetitions:...)` | The `output` variables of a program from the results of a run of it, each an `OutputResult` by its name: `kind`, `width`, `shape` and `values`, an enum of `.booleans`, `.integers` and `.numbers`. It takes `inputs`, `includes`, `timeStep`, `loopStrategy` and `device`, as the program was compiled with. |
| `joinBits(_:register:)` | One number for each repetition, whose bit `k` is what `register[k]` was measured as. |

## Schedules

A schedule is built of [operations](https://qrace-org.github.io/qrace/latest/control/reference/schedule.html), or read from a file, placed in time with the device configuration
and compiled for the clusters:

```swift
import QraceControl

let builder = try ScheduleBuilder(name: "excite", repetitions: 100)
try builder.add(.reset(qubits: ["q0"]))
try builder.add(.x(qubit: "q0"))
try builder.add(.measure(qubits: ["q0"]))

let device = try DeviceConfig(contentsOfFile: "device.json")
let hardware = try HardwareConfig(contentsOfFile: "hardware.json")
let timed = try compileToDevice(builder.build(), device: device)
let compiled = try compileTimedSchedule(timed, hardware: hardware)
print(compiled.clusters.keys)
```

| Swift | Gives |
| --- | --- |
| `ScheduleOperation.x(qubit:)`, `.squarePulse(...)`, ... | Each operation, under Python's name in camel case and its fields as labelled arguments. `LoopOperation` is `.loop`, `SteppedOperation` `.stepped`, `ConditionalOperation` `.conditional`, and a schedule done as one operation `.schedule`. |
| `ScheduleBuilder(name:repetitions:clocks:duration:)` | `add(_:label:relTime:refOp:refPt:refPtNew:timingConstraints:)` places one; `build()` gives the `Schedule`. |
| `TimingConstraint(...)` | When an operation starts relative to another, from and to a `ReferencePoint`. |
| `Schedule`, `TimedSchedule` | Read with `init(contentsOfFile:)` or `init(json:)`, and written with `toJSON()`. `schedule.withRepetitions(n)` is a copy run `n` times. |
| `compileToDevice(_:device:)` | The `TimedSchedule` of a schedule. |
| `compileTimedSchedule(_:hardware:)` | `CompiledInstructions`, as `compile` gives them. |

## Sequencers

A `Cluster` also runs its sequencers one by one, under Python's names in camel case:
`uploadSequence(slot:sequencer:_:)`, `armSequencer`, `startSequencer`, `stopSequencer`, `startAllSequencers`,
`stopAllSequencers`, `arm`, `getSequencerStatus`, `waitForSequencer(slot:sequencer:timeout:)`, `getAcquisitions`,
`deleteAcquisitionData`, `storeScopeAcquisition` and `checkErrorQueue`. A `Q1Sequence`, Python's `Sequence`, has a
`program` in Q1ASM and, by name, its `waveforms`, `weights` and `acquisitions`; `Q1Sequence(contentsOfFile:)` reads
one of [`qblox-instruments`' sequence files](https://qrace-org.github.io/qrace/latest/control/reference/qblox-cluster.html).

The settings are read and set with `setReferenceSource`, `setModuleParameter` and `getModuleParameter`,
`getSequencerConfig` and `updateSequencerConfig(slot:sequencer:changes:)`, `getScopeConfig` and `updateScopeConfig`,
`getIOChannelConfig`, `updateIOChannelConfig` and `getIOChannelScopeData`, and `getChannelMap`, `setChannelMap`,
`getAcquisitionChannelMap` and `setAcquisitionChannelMap`. A configuration is a `JSONValue`.

## SPI racks

```swift
import QraceControl

let chip = try Chip(contentsOfFile: "chip.toml")
let wiring = try Wiring(contentsOfFile: "wiring.toml")
let twin = try Twin(chip: chip, wiring: wiring)
defer { twin.stop() }
// In the laboratory this is a serial port, such as `/dev/ttyACM0`.
let rack = try await SpiRack.connect(to: twin.rackAddresses["spi"]!)
try await rack.addSpiModule(4, .s4g)
try await rack.setRamp(module: 4, dac: 1, Ramp(rate: 10e-3, maxStep: 0.1e-3))
try await rack.setCurrent(module: 4, dac: 1, to: 1.5e-3)
print(try await rack.getCurrent(module: 4, dac: 1))
```

| Swift | Gives |
| --- | --- |
| `SpiRack.connect(to:timeout:)` | A `SpiRack`, an actor, closed with `close()`. |
| `getFirmwareVersion()`, `getTemperature()`, `getBatteryVoltages()` | What the controller reports. |
| `addSpiModule(_:_:)`, `getModules()` | The modules of the rack, `.s4g` or `.d5a`, by address. |
| `setCurrent`, `getCurrent`, `setVoltage`, `getVoltage`, `setDacsZero` | The outputs, in amperes and volts. |
| `addCouplers(_:)`, `setCouplerCurrent(_:to:)`, `getCouplerCurrent(_:)` | The current of a [coupler](https://qrace-org.github.io/qrace/latest/control/reference/spi-rack.html#couplers) by its name. |
| `setSpan`, `getSpan`, `getStepsize` | The `Span` of a DAC, such as `.rangeMaxBi`. |
| `setRamp`, `getRamp`, `clearRamp` | The `Ramp` of a DAC. |
| `isRamping`, `stopRamp()` | Answered at once, without awaiting: they stop a ramp on its way. |

The calls of a [rack](https://qrace-org.github.io/qrace/latest/control/reference/spi-rack.html) are done one after the other, on a thread of its own.

## The twin

| Swift | Gives |
| --- | --- |
| `Chip`, `Wiring` | What the [twin](https://qrace-org.github.io/qrace/latest/control/reference/twin.html) plays. Each is made with `init(contentsOfFile:)`, for `.toml` too, or `init(toml:)`, and has `toJSON()`. |
| `Chip(transmons:resonators:...)`, `Wiring(drives:feedlines:...)` | The same made of values: `Transmon`, `Resonator` and `Coupler`, and `Connector`, `Feedline`, `FluxLine`, `BiasLine` and `Crosstalk`. |
| `Twin(chip:wiring:options:)` | A twin. The `TwinOptions` are the name of the `cluster` in the wiring, the `port`, the `seed` of the noise, `idn`, `modules`, a `ModuleType` by slot, and the `otherClusters` of the wiring, each an `OtherCluster` by name. |
| `clusterAddress`, `rackAddresses`, `otherClusterAddresses` | Where the cluster listens, and where each SPI rack and further cluster does, by name. |
| `stop()` | Nothing. Stops it: its instruments take no more connections. |

Call `stop()` once the clusters that connect to it are used no more, as with `defer` above. Without that, Swift may
stop a twin as soon as the program does not mention it any more, while a cluster is still connected.

## Errors

What the library refuses, and what fails on an instrument, is a `ControlError`. Its `kind` is `.connection`,
`.timeout`, `.protocolViolation`, `.instrument`, `.unsupported`, `.invalidInput`, `.stopped` or `.internalError`. A
mistake in a program has the `line` and the `column` it is at, from 1, and for many refusals a
[`detail`](https://qrace-org.github.io/qrace/latest/control/reference/errors.html), the text of JSON that says what it is about.

```swift
import QraceControl

let device = try DeviceConfig(contentsOfFile: "device.json")
let hardware = try HardwareConfig(contentsOfFile: "hardware.json")
do {
    _ = try compile("qubit q;\nflip q;", device: device, hardware: hardware)
} catch let error as ControlError {
    print("\(error.kind) at line \(error.line): \(error.message)")
}
```

An argument that is no value of its parameter, such as a negative number of repetitions, is a `ControlError` of the
kind `.invalidInput`. A file that cannot be read is the error Foundation has for that.
