<!-- Made from qrace-sdk/docs/src/running-on-a-backend.md of qrace by its releases: change it there. -->

# Running on a backend

A quantum computer that others use too is run through a server: you send it a circuit as a job, the job waits for its
turn, and you ask for what it measured. The server can be anywhere, also on this computer.

```text
 your program ──► qrace ──► qrace-cloud: who may use what
                               │
                               └──► qrace-runner: compiles the job with qrace-control ──► instruments, or their twin
```

You need the URL of the server, a token and the name of a backend. The server is a
[qrace-cloud](https://qrace-org.github.io/qrace-cloud/latest/): make the token on its page Tokens, for the project whose time
your jobs take. If you have none, [its tutorial](https://qrace-org.github.io/qrace-cloud/latest/tutorial.html) starts one on
your computer, with a simulated chip. A runner without a cloud takes [a key](https://qrace-org.github.io/qrace/latest/sdk/reference/provider.html#straight-to-a-runner)
in place of a token.

Each program below
[fits](https://qrace-org.github.io/qrace/latest/sdk/reference/transpiler.html) a Bell pair to the backend, runs it 1000 times and prints the counts: mostly `00` and
`11`, and a few others as a real device has noise.

In Swift:

```swift
import Qrace

let provider = try Provider(url: "http://localhost:8012/api/v1", token: "my-token")
let backend = try await provider.getBackend("sim_2q")

var circuit = try QuantumCircuit(2)
try circuit.h(0)
try circuit.cx(0, 1)
try circuit.measureAll()
let fitted = try await transpile(circuit, target: try await backend.target())

let job = try await backend.run(fitted.circuit, options: RunOptions(shots: 1000))
print(try await job.result().getCounts())
```

A job may wait for hours. Its id finds it again from another program, on another day: `provider.job(job_id)`.
[The reference](https://qrace-org.github.io/qrace/latest/sdk/reference/provider.html) has the rest: what a job says of itself, and what can go wrong.
