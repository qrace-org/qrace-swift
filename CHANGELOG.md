# Changelog

What changed in each version of the package. An entry starts with the component that it is about: `qrace-sdk` is the product
`Qrace`, `qrace-control` is `QraceControl` and `qrace-tuner` is `QraceTuner`. Versions are [those of qrace](./README.md#versions).

## [v2027.1.10] - 2027-01-02

### Added

- **qrace-sdk** in all ten languages: a backend is booked for a project or for calibration, and a booking tells its project, its
  task types and whether it is approved. A cloud before 2027.2 is refused as too old, and nothing is booked.
- **qrace-tuner** in all ten languages: the calibration seed has each qubit's anharmonicity, and the errors of its readout, its
  gates and its CZs, once the nodes that find them have run. They were measured and left out. The bias of a CZ has its unit, `A`.
- **qrace-tuner** in all ten languages: a program adds calibration nodes of its own, each given as two texts, and may analyse
  itself what they measure. Only Rust could add one, as functions.

### Changed

- **qrace-sdk**: a `Booking` has more fields. Code that makes one in Rust or Java no longer compiles, nor does Go code that
  compares two with `==`.

### Fixed

- **qrace-control**: on a device that gives `rxy.samples`, a rotation by a large angle, such as `rx(9) q;`, is played without its
  whole turns where its pulse would be beyond full scale. Before, it was refused.
- **qrace-tuner** in all ten languages: a node that changes the pulse of a qubit's gates, its readout or a CZ removes the fidelity that
  was measured with the old one. Before, it stayed beside the new pulse.

## [v2027.1.9] - 2027-01-02

### Added

- **qrace-sdk**: the language server draws the circuit of a program, or says why there is none, at the request `qrace/draw`.
- **qrace-tuner** in all ten languages: `limits` of a session, and a program or a current beyond one fails its node before it
  is played or set. In Rust, a `SessionConfig` that is written out needs `limits: None` to hold nothing back, as before.

### Fixed

- **qrace-sdk**: a `barrier` or a `delay` on very many qubits no longer takes seconds, in which an editor waited too.

## [v2027.1.8] - 2027-01-02

### Fixed

- **qrace-control**: a program includes files at most 100 times together. Twenty short files that each include the next one twice
  took many seconds, and a few more would never have ended.

## [v2027.1.7] - 2027-01-02

### Fixed

- **qrace-sdk**: a `for` over bits is refused as what is not evaluated yet, and no longer as a mistake.
- **qrace-sdk**: the documentation named a function `pow(a, b)`, which OpenQASM 3 programs cannot call: the word is that of the
  modifier. `a ** b` is the power.

## [v2027.1.6] - 2027-01-02

No change for Swift.

## [v2027.1.5] - 2027-01-01

### Changed

- Go and Swift: each example in qrace-go and qrace-swift has a test beside it, which runs it. In Swift only two were run, and in Go
  four were only compiled.

## [v2027.1.4] - 2027-01-01

### Added

- Go and Swift: [qrace-go](https://github.com/qrace-org/qrace-go) and [qrace-swift](https://github.com/qrace-org/qrace-swift) have
  a changelog, the documentation, examples and tests of their own. Each was only the code and a README.

### Fixed

- **qrace-control**: the twin no longer plays the mixer corrections of a sequencer. In 2027.1.3 they put a second sideband out,
  which made a calibration take several times as long and moved what was read.
- **qrace-tuner**: the NOTICE of every package names tergite-tuner, tergite-autocalibration and quantify-core, whose code it is
  partly a port of, with their authors and licences. It left them out.

## [v2027.1.3] - 2027-01-01

### Added

- **qrace-control** sets the current of a coupler by its name, from the `spi_config.toml` that says its DAC, its ramp and
  its limit: `add_couplers`, `set_coupler_current` and `get_coupler_current` of an SPI rack.
- **qrace-sdk** evaluates an alias (`let`) that joins bits a block declares with bits declared outside every block. It was
  refused.
- **qrace-sdk** evaluates a gate with a duration, `x[40ns] q;`, as the gate without it. It was refused.
- **qrace-sdk** folds an SVG drawing of a circuit to the `width` of a page, where it folded by its columns alone.
- **qrace-sdk** compares up to 4 runs in one histogram, by `draw_histogram_of_runs_svg`, and a histogram has probabilities in
  place of counts if it `should_show_probabilities`.

### Changed

- **qrace-control**: the twin plays the mixer corrections of a sequencer, and the offsets of a baseband module's outputs reach
  cables and park couplers. `Link::start_run` takes the outputs of the run.
- **qrace-sdk** draws a gate in SVG in the colour of its kind, and a delay in grey. Every gate was blue.
- **qrace-tuner**: `cz_parametrization` searches its currents as it does its frequencies, so a broad sweep takes half to a
  third of the time. `search = "grid"` still measures them all.
- **qrace-tuner**: `qubit_spectroscopy_vs_current` follows each qubit as the coupler pulls it, so `coupler_dc_spectroscopy`
  finds the curve of more couplers. Its dataset is NaN at the frequencies that a current did not measure.

### Fixed

- **qrace-tuner** writes into `results.json` at once that the qubits of a coupler parked elsewhere are to be calibrated again.
  A session that went on from a tune stopped right then took them as calibrated.

## [v2027.1.2] - 2027-01-01

The same code as 2027.1.1, under a new number.

## [v2027.1.1] - 2027-01-01

### Added

- **qrace-control** stops a run while another thread waits for it, by `stop_run` of a cluster, and by Ctrl-C in Python, Ruby and R.
- **qrace-control** says of each calibration of a converted program which frames it uses, also those that it only waits on.

### Fixed

- **qrace-sdk** downloads what a job measured once. Every language downloaded it twice, and again for each `status()` afterwards.
- **qrace-sdk** gives up on a download when nothing has come for 30 seconds, and no longer when all of it takes more than 5 minutes.
- **qrace-control** says that a name in a `delay` or a `barrier` of a calibration is neither a frame nor a qubit. It said that no
  qubit of the name was declared.

## [v2027.1.0] - 2027-01-01

The first release, 2027.1.0. Its candidates up to rc.5 had the servers `qrace-backend` and `qrace-cloud` too, which are now the
application [qrace-cloud](https://github.com/qrace-org/qrace-cloud).

### Added

- **qrace-sdk** builds circuits with Qiskit's names, reads and writes OpenQASM 3, reads OpenQASM 2, and draws circuits as
  text, SVG or LaTeX.
- **qrace-sdk** simulates circuits exactly or with noise, computes states, observables and gradients, and has ready-made
  circuits for search, phase estimation and arithmetic.
- **qrace-sdk** fits a circuit to a device and sends it to a backend as a job, with a token of a `qrace-cloud` or with a key
  that a `qrace-runner` knows.
- **qrace-sdk** lists one's projects of a `qrace-cloud` with the time left, asks for more of it, books chips, and runs a job on the
  time of a project that it names.
- **qrace-sdk** gives a job's counts, the bits of each shot, points in the IQ plane or the raw signal, by Qiskit's
  measurement levels, and saves and reads all that the backend kept of the job.
- **qrace-control** compiles OpenQASM 3 with OpenPulse for Qblox clusters, runs it and works out its outputs, and sets the
  currents and voltages of Qblox SPI racks.
- **qrace-control**: `qrace-twin` is a digital twin of the Qblox instruments, the wiring and the chip, so that all of qrace runs
  without hardware. `qrace-instruments-emulator` runs a cluster or an SPI rack of it alone, without a chip.
- **qrace-tuner** calibrates qubits, readout and couplers up to a CZ gate, from rough values, and writes the seed file that
  `qrace-runner` starts from.
- **qrace-sdk** says in the message of a refused job which circuit is at fault, and in which line and column.
- **qrace-control** says in which line and column of a program that it compiles a gate is on two qubits that the device does not join.
- All libraries work in Python, JavaScript and TypeScript, Java, C#, C++, Go, R, Swift, Dart, Ruby, Rust and C, with
  [the same capabilities](https://github.com/qrace-org/qrace/blob/v2027.1.0/docs/src/languages.md).
- [Packages of every language](https://github.com/qrace-org/qrace/blob/v2027.1.0/docs/src/installing.md), for Linux with glibc 2.34 or later on x86_64 and arm64, and for
  macOS on Apple silicon (R: Linux only).

[v2027.1.10]: https://github.com/qrace-org/qrace-swift/releases/tag/v2027.1.10
[v2027.1.9]: https://github.com/qrace-org/qrace-swift/releases/tag/v2027.1.9
[v2027.1.8]: https://github.com/qrace-org/qrace-swift/releases/tag/v2027.1.8
[v2027.1.7]: https://github.com/qrace-org/qrace-swift/releases/tag/v2027.1.7
[v2027.1.6]: https://github.com/qrace-org/qrace-swift/releases/tag/v2027.1.6
[v2027.1.5]: https://github.com/qrace-org/qrace-swift/releases/tag/v2027.1.5
[v2027.1.4]: https://github.com/qrace-org/qrace-swift/releases/tag/v2027.1.4
[v2027.1.3]: https://github.com/qrace-org/qrace-swift/releases/tag/v2027.1.3
[v2027.1.2]: https://github.com/qrace-org/qrace-swift/releases/tag/v2027.1.2
[v2027.1.1]: https://github.com/qrace-org/qrace-swift/releases/tag/v2027.1.1
[v2027.1.0]: https://github.com/qrace-org/qrace-swift/releases/tag/v2027.1.0
