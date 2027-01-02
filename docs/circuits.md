<!-- Made from qrace-sdk/docs/src/reference/swift.md of qrace by its releases: change it there. -->

# Circuits

The package builds, draws and simulates circuits in Swift, and fits them to a device. Its names are Qiskit's in Swift's
casing: `measure_all` is `measureAll`.

> [Installing](../README.md#install) has the `Package.swift` to use it with. The product is `Qrace`.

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

print(circuit.toQASM())
```

It needs Swift 6.2 or later, on Linux with glibc 2.34 or later (x86_64 or arm64), as RHEL 9 has, or on macOS 14 or
later (arm64).

The program above is the example [`bell`](../Examples/bell/main.swift). It goes in `Sources/program/main.swift`.

## Circuits

[Circuits](https://qrace-org.github.io/qrace/latest/sdk/reference/circuit.html) says what each method does. In Swift they are:

| | |
|---|---|
| `QuantumCircuit(numQubits, numClbits)` | Each is 0 if left out |
| `QuantumCircuit(qasm: text)`, `QuantumCircuit(contentsOfFile: path)` | The circuit a program is |
| `h`, `x`, `y`, `z`, `s`, `sdg`, `t`, `tdg`, `sx`, `id`, `p`, `rx`, `ry`, `rz`, `u`, `cx`, `cy`, `cz`, `ch`, `cp`, `crx`, `cry`, `crz`, `cu`, `swap`, `ccx`, `cswap` | The gates, with [Qiskit's order of arguments](https://qrace-org.github.io/qrace/latest/sdk/reference/circuit.html#gates): `rz(phi, qubit)` |
| `append(name, angles: [0.5], qubits: [0])` | A gate by its name. `angles` is left out for a gate without any |
| `measure(qubit, clbit)`, `measure(qubits, clbits)` | A qubit into a bit, or a list of qubits into a list of bits |
| `measureAll()`, `reset(qubit)` | |
| `barrier(0, 1)`, `barrier(qubits)`, `barrier()` | On these qubits, or on all of them |
| `delay(duration, qubits, unit: "ns")` | A qubit or a list of them, and `"ns"`, `"us"`, `"ms"` or `"s"` |
| `addQuantumRegister(size: 2, name: "a")`, `addClassicalRegister(size: 2, name: "b")` | |
| `numQubits`, `numClbits`, `qregs`, `cregs`, `parameters` | Properties, as they are in Qiskit |
| `rx("2 * theta", 0)`, `append(name, expressions: angles, qubits: qubits)` | A gate whose angles are the text of expressions with [parameters in it](https://qrace-org.github.io/qrace/latest/sdk/reference/circuit.html#parameters) |
| `assignParameters(values)` | A new circuit, with the values of a dictionary |
| `compose(other, qubits: [2, 0], clbits: [0])`, `inverse()`, `control(numCtrlQubits)`, `power(exponent)` | A new circuit, [made of others](https://qrace-org.github.io/qrace/latest/sdk/reference/circuit.html#circuits-of-circuits). The lists may be left out. One control is added if no number is given |
| `depth()`, `size()`, `toQASM()` | |
| `countOps()` | A dictionary of names and numbers |
| `instructions()` | [What the circuit does](https://qrace-org.github.io/qrace/latest/sdk/reference/evaluation.html#instructions), each gate, measurement and wait: its `name`, `params`, `qubits` and `clbits`, and for an `if_else` a `condition`, an `ifBlock` and an `elseBlock` |
| `draw()`, `draw(fold: 100)` | The circuit as [text](https://qrace-org.github.io/qrace/latest/sdk/reference/drawing.html). A `fold` of -1 is none |
| `drawSVG(fold: 20, width: 600, scale: 2, theme: .dark)` | The circuit as SVG. Each may be left out |
| `drawLaTeX(fold: 20)` | The circuit as [LaTeX](https://qrace-org.github.io/qrace/latest/sdk/reference/drawing.html#as-latex), for a paper |

A list of qubits is any sequence of `Int`: `[0, 1]`, or `0..<5`.

A circuit is a value, as an array is. `var other = circuit` is a copy, which takes no memory until one of the two is
changed, and a change to one is no change to the other.

`formatQASM(text)` formats a program, and `convertQASM2(text)` writes an OpenQASM 2 program as OpenQASM 3.

```swift
import Qrace

let circuit = try QuantumCircuit(qasm: "input float theta; qubit q; rx(theta) q;")
let assigned = try circuit.assignParameters(["theta": .pi / 2])
print(try assigned.draw())
```

## Simulating

```swift
import Qrace

var circuit = try QuantumCircuit(2)
try circuit.h(0)
try circuit.cx(0, 1)
try circuit.measureAll()

let noise = NoiseModel(
    depolarizing: 0.001,
    relaxation: Relaxation(t1: 50e-6, t2: 70e-6, gateSeconds: 20e-9)
)
let options = SimulationOptions(shots: 1000, seed: 7, noise: noise)
let result = try await simulate(circuit, options: options)
print(result.getCounts()["00"]!)
```

| Option | |
|---|---|
| `shots` | How many times the circuit is run: 1024 if left out |
| `seed` | What the random numbers start from. `result.seed` is the one a run had |
| `maxQubits` | The most qubits a circuit may use, unless its gates are Clifford gates alone: 28 if left out |
| `noise` | A [noise model](https://qrace-org.github.io/qrace/latest/sdk/reference/simulator.html#noise): `bitFlip`, `phaseFlip`, `depolarizing`, `depolarizingTwoQubit`, `depolarizingPair`, `readout0As1`, `readout1As0`, `relaxation`, `local` |
| `noise.local` | The [noise of some gates or qubits](https://qrace-org.github.io/qrace/latest/sdk/reference/simulator.html#noise-of-some-gates-or-qubits): an array of `LocalNoise(noise, gate: "cx", qubits: [0, 1])` |

Counts are a `[String: Int]`, which has no order: `sorted(by: <)` puts them in that of their keys.
`drawHistogramSVG(counts, scale: 2, theme: .dark, shouldShowProbabilities: true)` draws them as an
[SVG chart](https://qrace-org.github.io/qrace/latest/sdk/reference/drawing.html#a-histogram-of-counts): those of a simulation, or any other. `drawHistogramOfRunsSVG(runs)` compares up to
4 runs, each a `NamedCounts(name: "ideal", counts: counts)`, with the same options.

### In a program that does other work

`simulate`, `getStatevector`, `getExpectationValue`, `estimateExpectationValue`, `getGradient` and `transpile` may take
long. They are `async`, and work on threads of their own, so that no other task waits for one. As many run at once as
the machine has cores, and the rest wait for their turn, so a program may ask for hundreds. In a container that may use
fewer cores, it is still the number the machine has:

```swift
import Qrace

var circuits: [QuantumCircuit] = []
for numQubits in 1...3 {
    var circuit = try qft(numQubits)
    try circuit.measureAll()
    circuits.append(circuit)
}

try await withThrowingTaskGroup(of: Counts.self) { group in
    for circuit in circuits {
        group.addTask { try await simulate(circuit).getCounts() }
    }
    for try await counts in group {
        print(counts)
    }
}
```

A `QuantumCircuit`, a `Statevector`, a `SparsePauliOp` and a `Target` are `Sendable`: several tasks may use one at the
same time. A simulation cannot be stopped once it runs. A task that is cancelled before, or while it waits for its turn,
throws a `CancellationError` at once instead of starting one.

The ready-made circuits, the drawings and the methods of a state are no `async` functions, though a large one takes
seconds.

## States and observables

```swift
import Qrace

var circuit = try QuantumCircuit(2)
try circuit.h(0)
try circuit.cx(0, 1)

let state = try await getStatevector(circuit)
let observable = try SparsePauliOp([("ZZ", 1), ("XX", 0.5)])
for (bits, probability) in try state.probabilitiesDict().sorted(by: <) {
    print("\(bits): \(probability)")
}
print(try state.expectationValue(observable))
```

| | |
|---|---|
| `getStatevector(circuit)` | The [state](https://qrace-org.github.io/qrace/latest/sdk/reference/observables.html#from-a-state) a circuit that measures nothing leaves |
| `Statevector(label: label)` | A [state](https://qrace-org.github.io/qrace/latest/sdk/reference/observables.html#from-a-label) with a letter a qubit, such as `+0` |
| `state.probabilities()` | A `[Double]` |
| `state.amplitudes()`, `state.amplitude(index)` | A `[Complex]`, which takes as much memory again as the state, and one of them. A `Complex` has a `real` and an `imaginary` part |
| `state.probabilitiesDict()` | A dictionary of the values that can be measured, for 20 qubits at most |
| `getExpectationValue(circuit, observable)` | What an observable is expected to measure of a circuit, with no state asked for: also of a [Clifford circuit](https://qrace-org.github.io/qrace/latest/sdk/reference/observables.html#from-a-circuit) on up to 10,000 qubits |
| `estimateExpectationValue(circuit, observable, options: …)` | What it is expected to measure [on noisy qubits](https://qrace-org.github.io/qrace/latest/sdk/reference/observables.html#on-noisy-qubits), or after what the circuit measures: the mean over the shots |
| `state.expectationValue(observable)`, `getExpectationValueOfCounts(counts, observable)` | What an observable is expected to measure |

A state is freed when nothing uses it any more. One of 20 qubits takes 16 MiB, and one of 28 takes 4 GiB.

### Gradients

`getGradient` gives how fast the value of an observable grows with each parameter, for an optimizer that goes downhill:

```swift
import Qrace

let energy = try SparsePauliOp([("ZZ", 1), ("XI", 0.5), ("IX", 0.5)])
let ansatz = try realAmplitudes(2, entanglement: .linear, reps: 1)

var angles = Dictionary(uniqueKeysWithValues: ansatz.parameters.map { ($0, 0.1) })
for _ in 0..<200 {
    let gradient = try await getGradient(ansatz, angles, energy)
    for (name, slope) in zip(ansatz.parameters, gradient) {
        angles[name]! -= 0.2 * slope
    }
}
print(try await getExpectationValue(try ansatz.assignParameters(angles), energy))
```

It is a `[Double]` with a number a parameter, in the order of `circuit.parameters`. Every parameter is given a value.
[Gradients](https://qrace-org.github.io/qrace/latest/sdk/reference/observables.html#gradients) says which circuits have one.

## Ready-made circuits

[Ready-made circuits](https://qrace-org.github.io/qrace/latest/sdk/reference/algorithms.html) says what each is for. In Swift each is a function that gives a `QuantumCircuit`:

```swift
import Qrace

let oracle = try groverOracle(["10110"])
let step = try groverOperator(oracle)
let numSteps = try optimalNumIterations(numSolutions: 1, numQubits: 5)  // 1 value marked, of the 32 of 5 qubits

var start = try QuantumCircuit(5)
for qubit in 0..<5 {
    try start.h(qubit)
}
let search = try start.compose(try step.power(numSteps))
print(try await getStatevector(search).probabilitiesDict()["10110"]!)
```

| | |
|---|---|
| `qft(numQubits)`, `phaseEstimation(numEvaluationQubits, unitary)` | |
| `groverOracle(markedStates)`, `groverOperator(oracle, statePreparation: start)` | The values are texts, as keys of counts. The search starts from every value alike if `statePreparation` is left out |
| `optimalNumIterations(numSolutions: 1, numQubits: 5)` | An `Int` |
| `realAmplitudes(numQubits, entanglement: .linear, reps: 1)`, `efficientSU2(numQubits, entanglement: .linear, reps: 1)` | The entanglement is `.reverseLinear`, as if left out, `.linear`, `.circular` or `.full`. There are 3 `reps` if left out |
| `qaoaAnsatz(costOperator, reps: 1)` | The cost is a `SparsePauliOp`. There is 1 of `reps` if left out |
| `adder(numStateQubits)`, `multiplier(numStateQubits)` | |
| `prepareState(amplitudes)` | A `[Complex]`, such as what `state.amplitudes()` gives |

## Fitting a circuit to a device

```swift
import Qrace

var circuit = try QuantumCircuit(3)
try circuit.h(0)
try circuit.cx(0, 1)
try circuit.cx(0, 2)
try circuit.measureAll()

let target = try Target(numQubits: 3, couplingMap: [(0, 1), (1, 2)], basisGates: ["rx", "ry", "rz", "cz"])
let fitted = try await transpile(circuit, target: target, options: TranspileOptions(optimizationLevel: 3))
print(fitted.circuit.toQASM())
print(fitted.finalLayout)
```

[Fitting a circuit to a device](https://qrace-org.github.io/qrace/latest/sdk/reference/transpiler.html) says what is done, and what is refused. In Swift it is:

| | |
|---|---|
| `Target(numQubits: 3, couplingMap: pairs, basisGates: names)` | A device of qubits numbered from 0 |
| `Target(deviceConfig: text)` | The one a device configuration of qrace-control describes, in JSON or YAML |
| `target.qubits`, `target.couplingMap` | The numbers of its qubits, and the pairs of them a gate can be on |
| `transpile(circuit, target: target, options: options)` | The `circuit`, on hardware qubits, its `initialLayout` and its `finalLayout` |

The options are `optimizationLevel`, from 0 to 3 and 2 if left out, `initialLayout`, a list of the target's qubits, and
`shouldResetQubits`, which is `true` if left out.

qrace-control [runs the fitted circuit](running-on-hardware.md) and gives, for each bit, a 0 or a 1 for every
measurement into it, shot by shot. `getCountsOfShots` counts them under the keys a simulation has:

```swift
import Qrace

let circuit = try QuantumCircuit(qasm: "bit[2] c; c[0] = measure $0; c[1] = measure $1;")
let measured: [String: [Double]] = ["c[0]": [0, 1, 1], "c[1]": [0, 0, 1]]
for (bits, count) in try getCountsOfShots(circuit, measured).sorted(by: <) {
    print("\(bits): \(count)")
}
```

The circuit is the one that ran, that of `transpile`.

## Running on a backend

A [backend](https://qrace-org.github.io/qrace/latest/sdk/reference/provider.html) is a quantum computer that takes circuits as jobs, through a server at any address:

```swift
import Qrace

let backend = try await Provider(url: "http://localhost:8012/api/v1", token: "my-token").getBackend("sim_2q")
let fitted = try await transpile(circuit, target: try await backend.target())
let job = try await backend.run(fitted.circuit, options: RunOptions(shots: 1000))
print(try await job.result().getCounts())
```

| | |
|---|---|
| `Provider(url:token:)` | The cloud, and a token from its page Tokens |
| `Provider(url:client:keyFile:)` | [A runner itself](https://qrace-org.github.io/qrace/latest/sdk/reference/provider.html#straight-to-a-runner), with a private key it knows the public one of |
| `provider.forUser(user)` | The same runner for one of your own users |
| `provider.backends()`, `provider.getBackend(name)` | The backends it knows, or the one of a name |
| `provider.job(jobId)` | A job that was sent before |
| `provider.projects()`, `provider.requests()` | Each `Project` [with the time left](https://qrace-org.github.io/qrace/latest/sdk/reference/provider.html#projects-and-their-time), and each `Request`, with the answer |
| `provider.createTimeRequest(projectId:qpuSeconds:reason:)` | Asks for more time, and gives the request's id |
| `backend.name`, `version`, `description`, `numQubits`, `isOnline`, `isSimulator` | What the server said of it |
| `backend.target()` | Its gates and couplings, asked of the server |
| `backend.run(circuits, options: RunOptions(shots: 1024, measLevel: .classified, measReturn: nil, projectId: nil))` | Sends one circuit or several, as one `Job`, [measured](https://qrace-org.github.io/qrace/latest/sdk/reference/provider.html#shots-points-and-signals) as `MeasLevel` and `MeasReturnType` say. `projectId` is [the project](https://qrace-org.github.io/qrace/latest/sdk/reference/provider.html#projects-and-their-time) whose time it takes |
| `backend.bookingRules()` | A `BookingRules`: [what a booking may be](https://qrace-org.github.io/qrace/latest/sdk/reference/provider.html#bookings) |
| `backend.bookings()`, `backend.myBookings()` | The bookings that have not ended, or your own, each a `Booking` |
| `backend.createBooking(startsAt:endsAt:)`, `backend.changeBooking(bookingId, startsAt:endsAt:)`, `backend.cancelBooking(bookingId)` | Books the backend and gives the booking's id, moves the booking, or cancels it. The times are `Date`s |
| `backend.createBooking(startsAt:endsAt:options:)` | Books it [for a project or for calibration](https://qrace-org.github.io/qrace/latest/sdk/reference/provider.html#bookings). `BookingOptions` has the `projectId`, the `taskTypes`, `.ordinary` or `.calibration`, and the `reason` |
| `job.jobId`, `job.status()` | Its id, and how far it is: a `JobStatus`, of which `status.isFinal` says whether the job has ended |
| `job.wait(timeout:)` | The `JobStatus` once it has ended, or the `Duration` is over |
| `job.result()` | Waits for its end, and gives a `JobResult` |
| `job.data()`, `job.saveData(path)` | Waits for its end, and gives [all that it measured](https://qrace-org.github.io/qrace/latest/sdk/reference/provider.html#the-data-of-a-job) as `JobData`, or saves it |
| `job.cancel()` | Asks the backend to cancel it |
| `result.shots`, `result.getCounts(circuit:)` | How many times each circuit was run, and what one of them measured |
| `result.getMemory(circuit:)` | The bits of each shot, in the order they were run |
| `result.getPoints(circuit:)` | At measurement levels 1 and 0, the points of each measured bit, as `Complex` numbers |
| `JobData.read(path)` | The data of a job that `saveData` saved |
| `data.measurements` | Each `JobData.Measurement`: its `circuit`, `qubit`, `clbit`, `points()`, and the `frequency` and `start` of a signal |

A task that is cancelled waits no longer, and the job goes on.

## Errors

What the library refuses is thrown as a `QraceError`:

```swift
import Qrace

do {
    _ = try QuantumCircuit(qasm: "qubit q;\nh q")
} catch let error as QraceError {
    print("\(error.kind) at \(error.line):\(error.column): \(error.message)")
}
```

`line` and `column` are where in a program the mistake is, from 1, and 0 if it is in none. `kind` is `.invalidInput`,
`.unsupported` or `.internalError`, a fault of qrace's own. A provider and what comes from it also have
`.connectionError`, `.timeout` and `.backendError`, for a [job that failed](https://qrace-org.github.io/qrace/latest/sdk/reference/provider.html#what-goes-wrong) too.

An argument that is a mistake in the program that calls, such as a qubit or a number of shots below 0, is a
`QraceError` of the kind `.invalidInput` too, whose message names it.
