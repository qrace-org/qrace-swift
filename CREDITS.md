# Credits

qrace is by Chalmers Next Labs AB.

## qrace

### Martin Ahindura

- Architect of the whole: the components, what each does, and how they fit together
- qrace-sdk, qrace-control, qrace-twin and qrace-tuner, in Rust
- The packages for the other languages, and the command `qrace`
- The documentation, the tests and the releases

Much of it is a port of earlier projects, and the people below made those what they are. The history of qrace begins with that
of [tergite-backend](https://github.com/tergite/tergite-backend), whose authors are in
[the credits of qrace-cloud](https://github.com/qrace-org/qrace-cloud/blob/main/CREDITS.md).

## qrace-sdk

It comes from the [tergite](https://github.com/tergite/tergite) SDK.

### Miroslav Dobsicek

- The first version of the tergite SDK, on Qiskit
- Demonstrations of quantum computing with high-performance computing

### Axel Andersson

- Support for OpenPulse
- Demonstrations of quantum computing with high-performance computing

### Stefan Hill

- Demonstrations of quantum computing with high-performance computing

### Martin Ahindura

- Authentication by bearer token
- Unit and integration tests, and the CI/CD pipelines
- The end-to-end test suite
- Implementation of the CZ gate

### Adilet Tuleuov

- Implementation of the CZ gate

### Pontus Vikstål

- Implementation of the CZ gate

### Raiyan Yahya

- The end-to-end test suite

## qrace-control

Its compiler for Qblox clusters is in part a port of
[qblox-scheduler](https://gitlab.com/qblox/packages/software/qblox-scheduler), by Qblox. [NOTICE](./NOTICE) has its licence.

## qrace-twin

It is a port of [tergite-twin](https://github.com/tergite/tergite-twin).

### Martin Ahindura

- Architect of tergite-twin: its first simulator, of a single transmon and the Q1 sequencers, and the integrated twin

### Adilet Tuleuov

- Architect of [tergite-chipcal](https://github.com/tergite/tergite-chipcal), whose model of transmons, flux-tunable
  couplers and their CZ tergite-twin ports

### Eleftherios Moschandreou

- Architect of tergite-autocalibration, which tergite-chipcal was developed with a lot of help from

## qrace-tuner

It is a port of [tergite-tuner](https://github.com/tergite/tergite-tuner), which was
[tergite-autocalibration](https://github.com/tergite/tergite-autocalibration) before.

### Gustav Grännsjö

- The first version of tergite-autocalibration

### Johan Blomberg

- The first version of tergite-autocalibration

### Eleftherios Moschandreou

- The revised second version of tergite-autocalibration
- The first full proof of concept of a chip's full calibration

### Liangyu Chen

- Improvements on the automatic tune-up of the CZ gate

### Tong Liu

- Demodulation channels
- Recalibration

### Michele Faucci Giannelli

- The automated scan for the CZ gate's starting parameters: bias current, amplitude, frequency, and time if not fixed

### Stefan Hill

- The command-line interface and infrastructural components
- Work on turning the application into a library

### Amr Osman

- Improvements on the automatic tune-up of the CZ gate

### Damien Crielaard

- The dataset browser

### Joel Sandås

- Documentation of the first nodes that calibrate a single qubit

### Pontus Vikstål, Abdullah-Al Amin, Adilet Tuleuov, Axel Andersson and Theresa Fuchs

- Contributions to tergite-autocalibration

### Martin Ahindura

- The simpler interface of tergite-tuner, made to be used as a library
