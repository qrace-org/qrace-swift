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
//
// Generated from the abi.json of qrace_tuner by qrace-control-bindgen. Do not edit.

import CQraceTuner

extension QraceTunerLayer {
    /// The version of the library this was generated from.
    static let version = "2027.1.10"

    static func check(_ status: Int32) throws {
        if status == 0 {
            return
        }
        throw LibraryFailure.make(
            status: Status.read(status),
            message: readText(qrace_tuner_last_error_message()) ?? "",
            line: 0,
            column: 0,
            detail: nil
        )
    }

    static func takeText(_ text: UnsafeMutablePointer<CChar>?) -> String? {
        defer { qrace_tuner_free_string(text) }
        return readText(text)
    }

    /// Analyses a dataset for one element, with no instrument, and gives what it found: fits the caller frees
    /// with `qrace_tuner_fits_free`.
    static func analyse(node: String?, dataset: Dataset?, element: String?) throws -> Fits {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(dataset) {} }
        let nodeNative = try arena.copyText(node)
        let datasetNative = dataset?.pointer
        let elementNative = try arena.copyText(element)
        var fitsNative: OpaquePointer?
        try check(qrace_tuner_analyse(nodeNative, datasetNative, elementNative, &fitsNative))
        return Fits(fitsNative)
    }

    /// Writes to `*attributes` what the dataset was run with, a JSON object. It is the dataset's: do not free it.
    static func datasetGetAttributes(dataset: Dataset?) throws -> String? {
        defer { withExtendedLifetime(dataset) {} }
        let datasetNative = dataset?.pointer
        var attributesNative: UnsafePointer<CChar>?
        try check(qrace_tuner_dataset_get_attributes(datasetNative, &attributesNative))
        return readText(attributesNative)
    }

    /// Writes to `*axis` the axis at `index`, from 0, in the order of their names.
    static func datasetGetAxis(dataset: Dataset?, index: Int) throws -> Axis {
        defer { withExtendedLifetime(dataset) {} }
        let datasetNative = dataset?.pointer
        let indexNative = index
        var axisNative = CQraceTuner.QraceTunerAxis()
        try check(qrace_tuner_dataset_get_axis(datasetNative, indexNative, &axisNative))
        return Axis.read(axisNative)
    }

    /// Writes to `*count` how many axes the dataset has.
    static func datasetGetAxisCount(dataset: Dataset?) throws -> Int {
        defer { withExtendedLifetime(dataset) {} }
        let datasetNative = dataset?.pointer
        var countNative = Int()
        try check(qrace_tuner_dataset_get_axis_count(datasetNative, &countNative))
        return countNative
    }

    /// Writes to `*variable` the variable at `index`, from 0, in the order of their names.
    static func datasetGetVariable(dataset: Dataset?, index: Int) throws -> Variable {
        defer { withExtendedLifetime(dataset) {} }
        let datasetNative = dataset?.pointer
        let indexNative = index
        var variableNative = CQraceTuner.QraceTunerVariable()
        try check(qrace_tuner_dataset_get_variable(datasetNative, indexNative, &variableNative))
        return Variable.read(variableNative)
    }

    /// Writes to `*count` how many variables the dataset has.
    static func datasetGetVariableCount(dataset: Dataset?) throws -> Int {
        defer { withExtendedLifetime(dataset) {} }
        let datasetNative = dataset?.pointer
        var countNative = Int()
        try check(qrace_tuner_dataset_get_variable_count(datasetNative, &countNative))
        return countNative
    }

    /// Reads the dataset recorded in the folder at `path`, as a session with an output writes it. It is the
    /// caller's, to free with `qrace_tuner_dataset_free`.
    static func datasetRead(path: String?) throws -> Dataset {
        let arena = Arena()
        defer { arena.free() }
        let pathNative = try arena.copyText(path)
        var datasetNative: OpaquePointer?
        try check(qrace_tuner_dataset_read(pathNative, &datasetNative))
        return Dataset(datasetNative)
    }

    /// Reads a device configuration from TOML or JSON text, and checks it.
    ///
    /// On success `*config` is a handle to free with `qrace_tuner_device_config_free`; on failure it is null.
    /// Text that is not a device configuration, or a format it is not read from, is `QRACE_TUNER_INVALID_INPUT`.
    static func deviceConfigRead(text: String?, format: QraceControlFormat) throws -> DeviceConfig {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var configNative: OpaquePointer?
        try check(qrace_tuner_device_config_read(textNative, formatNative, &configNative))
        return DeviceConfig(configNative)
    }

    /// Writes a device configuration to `*json`, each element with its `all` section under it. Free it with
    /// `qrace_tuner_free_string`.
    static func deviceConfigToJson(config: DeviceConfig?) throws -> String? {
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_tuner_device_config_to_json(configNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Reads a device state from JSON, as a run's `results.json`, or TOML text, and checks it: its elements'
    /// values, and each status `calibrated` or `not_calibrated`. Free it with `qrace_tuner_device_state_free`.
    static func deviceStateRead(text: String?, format: QraceControlFormat) throws -> DeviceState {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var stateNative: OpaquePointer?
        try check(qrace_tuner_device_state_read(textNative, formatNative, &stateNative))
        return DeviceState(stateNative)
    }

    /// Writes a device state to `*toml` as a calibration seed file, `calibration.seed.toml`, which qrace-runner starts from.
    /// The couplers are numbered from 0, in the order of their names. Free it with `qrace_tuner_free_string`.
    static func deviceStateToCalibrationSeed(state: DeviceState?) throws -> String? {
        defer { withExtendedLifetime(state) {} }
        let stateNative = state?.pointer
        var tomlNative: UnsafeMutablePointer<CChar>?
        try check(qrace_tuner_device_state_to_calibration_seed(stateNative, &tomlNative))
        return takeText(tomlNative)
    }

    /// Writes a device state to `*json`, as a run's `results.json`. Free it with `qrace_tuner_free_string`.
    static func deviceStateToJson(state: DeviceState?) throws -> String? {
        defer { withExtendedLifetime(state) {} }
        let stateNative = state?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_tuner_device_state_to_json(stateNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Writes to `*fit` the value at `index`, from 0, in the order of their names.
    static func fitsGet(fits: Fits?, index: Int) throws -> Fit {
        defer { withExtendedLifetime(fits) {} }
        let fitsNative = fits?.pointer
        let indexNative = index
        var fitNative = CQraceTuner.QraceTunerFit()
        try check(qrace_tuner_fits_get(fitsNative, indexNative, &fitNative))
        return Fit.read(fitNative)
    }

    /// Writes to `*count` how many values the fits hold.
    static func fitsGetCount(fits: Fits?) throws -> Int {
        defer { withExtendedLifetime(fits) {} }
        let fitsNative = fits?.pointer
        var countNative = Int()
        try check(qrace_tuner_fits_get_count(fitsNative, &countNative))
        return countNative
    }

    /// The device file of the device as calibrated: OpenPulse that a program includes as `device.inc` to
    /// run the calibrated gates through qrace-control. The text is the caller's, to free with
    /// `qrace_tuner_free_string`.
    static func getDeviceFile(session: Session?) throws -> String? {
        defer { withExtendedLifetime(session) {} }
        let sessionNative = session?.pointer
        var openpulseNative: UnsafeMutablePointer<CChar>?
        try check(qrace_tuner_get_device_file(sessionNative, &openpulseNative))
        return takeText(openpulseNative)
    }

    /// The device state: each element's values, and its status per node, which a later session may start from.
    /// It is the caller's, to free with `qrace_tuner_device_state_free`.
    static func getDeviceState(session: Session?) throws -> DeviceState {
        defer { withExtendedLifetime(session) {} }
        let sessionNative = session?.pointer
        var stateNative: OpaquePointer?
        try check(qrace_tuner_get_device_state(sessionNative, &stateNative))
        return DeviceState(stateNative)
    }

    /// Reads a hardware configuration from JSON or YAML text, and checks it as qrace-control's
    /// `qrace_control_hardware_config_read` does. Free it with `qrace_tuner_hardware_config_free`.
    static func hardwareConfigRead(text: String?, format: QraceControlFormat) throws -> HardwareConfig {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var configNative: OpaquePointer?
        try check(qrace_tuner_hardware_config_read(textNative, formatNative, &configNative))
        return HardwareConfig(configNative)
    }

    /// Writes a hardware configuration to `*json`. Free it with `qrace_tuner_free_string`.
    static func hardwareConfigToJson(config: HardwareConfig?) throws -> String? {
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_tuner_hardware_config_to_json(configNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Reads limits from TOML or JSON text, as `qrace_tuner_device_config_read` reads a device
    /// configuration. Free them with `qrace_tuner_limits_free`.
    static func limitsRead(text: String?, format: QraceControlFormat) throws -> Limits {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var limitsNative: OpaquePointer?
        try check(qrace_tuner_limits_read(textNative, formatNative, &limitsNative))
        return Limits(limitsNative)
    }

    /// Writes limits to `*json`. Free it with `qrace_tuner_free_string`.
    static func limitsToJson(limits: Limits?) throws -> String? {
        defer { withExtendedLifetime(limits) {} }
        let limitsNative = limits?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_tuner_limits_to_json(limitsNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Reads a node configuration from TOML or JSON text, as `qrace_tuner_device_config_read` reads a device
    /// configuration. Free it with `qrace_tuner_node_config_free`.
    static func nodeConfigRead(text: String?, format: QraceControlFormat) throws -> NodeConfig {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var configNative: OpaquePointer?
        try check(qrace_tuner_node_config_read(textNative, formatNative, &configNative))
        return NodeConfig(configNative)
    }

    /// Writes a node configuration to `*json`. Free it with `qrace_tuner_free_string`.
    static func nodeConfigToJson(config: NodeConfig?) throws -> String? {
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_tuner_node_config_to_json(configNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Writes to `*name` what a node is called. It is valid until the node is freed.
    static func nodeGetName(node: Node?) throws -> String? {
        defer { withExtendedLifetime(node) {} }
        let nodeNative = node?.pointer
        var nameNative: UnsafePointer<CChar>?
        try check(qrace_tuner_node_get_name(nodeNative, &nameNative))
        return readText(nameNative)
    }

    /// Reads a node of the caller's from its `text`, TOML, and its `program`, OpenQASM 3, both the texts themselves and not
    /// files, and checks it. Free it with `qrace_tuner_node_free`. One that is wrong is `QRACE_TUNER_INVALID_INPUT`, with
    /// the line of its text in the message.
    static func nodeRead(text: String?, program: String?) throws -> Node {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let programNative = try arena.copyText(program)
        var nodeNative: OpaquePointer?
        try check(qrace_tuner_node_read(textNative, programNative, &nodeNative))
        return Node(nodeNative)
    }

    /// Opens a session, connecting to each cluster, and to the SPI rack with couplers. The configuration is copied.
    /// The session is the caller's, to close with `qrace_tuner_close`.
    static func open(config: SessionConfig?) throws -> Session {
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        var sessionNative: OpaquePointer?
        try check(qrace_tuner_open(configNative, &sessionNative))
        return Session(sessionNative)
    }

    /// Writes to `*outcome` the element at `index`, from 0, in the order of their names, and what the node found
    /// of it.
    static func runGet(run: Run?, index: Int) throws -> Outcome {
        defer { withExtendedLifetime(run) {} }
        let runNative = run?.pointer
        let indexNative = index
        var outcomeNative = CQraceTuner.QraceTunerOutcome()
        try check(qrace_tuner_run_get(runNative, indexNative, &outcomeNative))
        return Outcome.read(outcomeNative)
    }

    /// Writes to `*count` how many elements the node ran for.
    static func runGetCount(run: Run?) throws -> Int {
        defer { withExtendedLifetime(run) {} }
        let runNative = run?.pointer
        var countNative = Int()
        try check(qrace_tuner_run_get_count(runNative, &countNative))
        return countNative
    }

    /// What the node measured. The dataset is the caller's, to free with `qrace_tuner_dataset_free`, and may outlive the
    /// run.
    static func runGetDataset(run: Run?) throws -> Dataset {
        defer { withExtendedLifetime(run) {} }
        let runNative = run?.pointer
        var datasetNative: OpaquePointer?
        try check(qrace_tuner_run_get_dataset(runNative, &datasetNative))
        return Dataset(datasetNative)
    }

    /// What the node found of the element at `index`, from 0. That of an element that is not calibrated is
    /// `QRACE_TUNER_INVALID_INPUT`. The fits are the caller's, to free with `qrace_tuner_fits_free`, and may outlive the run.
    static func runGetFits(run: Run?, index: Int) throws -> Fits {
        defer { withExtendedLifetime(run) {} }
        let runNative = run?.pointer
        let indexNative = index
        var fitsNative: OpaquePointer?
        try check(qrace_tuner_run_get_fits(runNative, indexNative, &fitsNative))
        return Fits(fitsNative)
    }

    /// Writes to `*node` the name of the node that ran. It is valid until the run is freed.
    static func runGetNode(run: Run?) throws -> String? {
        defer { withExtendedLifetime(run) {} }
        let runNative = run?.pointer
        var nodeNative: UnsafePointer<CChar>?
        try check(qrace_tuner_run_get_node(runNative, &nodeNative))
        return readText(nodeNative)
    }

    /// Runs one node for every qubit, or every coupler, calibrated or not, and gives its run: each element's
    /// fits or failure, and its dataset. The run is the caller's, to free with `qrace_tuner_run_free`.
    static func runNode(session: Session?, node: String?) throws -> Run {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(session) {} }
        let sessionNative = session?.pointer
        let nodeNative = try arena.copyText(node)
        var runNative: OpaquePointer?
        try check(qrace_tuner_run_node(sessionNative, nodeNative, &runNative))
        return Run(runNative)
    }

    /// Says at which address a cluster of the hardware configuration is, `HOST` or `HOST:PORT`.
    static func sessionConfigAddCluster(config: SessionConfig?, name: String?, address: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        let nameNative = try arena.copyText(name)
        let addressNative = try arena.copyText(address)
        try check(qrace_tuner_session_config_add_cluster(configNative, nameNative, addressNative))
    }

    /// Sets the nodes that `node` runs after, in place of those it runs after in the graph.
    static func sessionConfigAddDependency(config: SessionConfig?, node: String?, nodes: [String?]) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        let nodeNative = try arena.copyText(node)
        let nodesNative = arena.copyArray(try nodes.map { try arena.copyText($0) })
        let nodeCountNative = try getLength("node_count", [nodes.count])
        try check(qrace_tuner_session_config_add_dependency(configNative, nodeNative, nodesNative, nodeCountNative))
    }

    /// Adds a node of the caller's to those the session may run. It runs after the nodes its `after` names, which are the
    /// library's or were added before it. A name that is taken, and an `after` that names no node, are
    /// `QRACE_TUNER_INVALID_INPUT`.
    static func sessionConfigAddNode(config: SessionConfig?, node: Node?) throws {
        defer { withExtendedLifetime(config) {} }
        defer { withExtendedLifetime(node) {} }
        let configNative = config?.pointer
        let nodeNative = node?.pointer
        try check(qrace_tuner_session_config_add_node(configNative, nodeNative))
    }

    /// Makes the configuration of a session for these qubits, numbered from 0 in this order in the device file.
    /// The address of each cluster of the hardware configuration is still to be added. The documents are copied:
    /// they may be freed once it returns. Free it with `qrace_tuner_session_config_free`.
    static func sessionConfigNew(
        qubits: [String?],
        deviceConfig: DeviceConfig?,
        hardwareConfig: HardwareConfig?
    ) throws -> SessionConfig {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(deviceConfig) {} }
        defer { withExtendedLifetime(hardwareConfig) {} }
        let qubitsNative = arena.copyArray(try qubits.map { try arena.copyText($0) })
        let qubitCountNative = try getLength("qubit_count", [qubits.count])
        let deviceConfigNative = deviceConfig?.pointer
        let hardwareConfigNative = hardwareConfig?.pointer
        var configNative: OpaquePointer?
        try check(qrace_tuner_session_config_new(qubitsNative, qubitCountNative, deviceConfigNative, hardwareConfigNative, &configNative))
        return SessionConfig(configNative)
    }

    /// Sets the couplers to tune, each of two of the qubits. They need `qrace_tuner_session_config_set_spi`.
    static func sessionConfigSetCouplers(config: SessionConfig?, couplers: [String?]) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        let couplersNative = arena.copyArray(try couplers.map { try arena.copyText($0) })
        let couplerCountNative = try getLength("coupler_count", [couplers.count])
        try check(qrace_tuner_session_config_set_couplers(configNative, couplersNative, couplerCountNative))
    }

    /// Sets how far the session may go: what is beyond a limit fails its node before it is played or set.
    static func sessionConfigSetLimits(config: SessionConfig?, limits: Limits?) throws {
        defer { withExtendedLifetime(config) {} }
        defer { withExtendedLifetime(limits) {} }
        let configNative = config?.pointer
        let limitsNative = limits?.pointer
        try check(qrace_tuner_session_config_set_limits(configNative, limitsNative))
    }

    /// Sets how each node is run, in place of the defaults.
    static func sessionConfigSetNodeConfig(config: SessionConfig?, nodeConfig: NodeConfig?) throws {
        defer { withExtendedLifetime(config) {} }
        defer { withExtendedLifetime(nodeConfig) {} }
        let configNative = config?.pointer
        let nodeConfigNative = nodeConfig?.pointer
        try check(qrace_tuner_session_config_set_node_config(configNative, nodeConfigNative))
    }

    /// Sets the folder that what the session measures and finds is written to. Nothing is written without one.
    static func sessionConfigSetOutput(config: SessionConfig?, output: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        let outputNative = try arena.copyText(output)
        try check(qrace_tuner_session_config_set_output(configNative, outputNative))
    }

    /// Sets where the couplers' currents come from: which DAC biases each, and the port of the SPI rack, a serial
    /// port or `socket://HOST:PORT`.
    static func sessionConfigSetSpi(config: SessionConfig?, spiConfig: SpiConfig?, spiPort: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(config) {} }
        defer { withExtendedLifetime(spiConfig) {} }
        let configNative = config?.pointer
        let spiConfigNative = spiConfig?.pointer
        let spiPortNative = try arena.copyText(spiPort)
        try check(qrace_tuner_session_config_set_spi(configNative, spiConfigNative, spiPortNative))
    }

    /// Sets what an earlier session found, laid over the device configuration.
    static func sessionConfigSetStart(config: SessionConfig?, start: DeviceState?) throws {
        defer { withExtendedLifetime(config) {} }
        defer { withExtendedLifetime(start) {} }
        let configNative = config?.pointer
        let startNative = start?.pointer
        try check(qrace_tuner_session_config_set_start(configNative, startNative))
    }

    /// Sets how long a cluster may take to answer, and to run a program beyond how long it plays: 60,000 ms if
    /// this is not called.
    static func sessionConfigSetTimeout(config: SessionConfig?, timeoutMs: UInt64) throws {
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        let timeoutMsNative = timeoutMs
        try check(qrace_tuner_session_config_set_timeout(configNative, timeoutMsNative))
    }

    /// Reads an SPI configuration from TOML or JSON text, as `qrace_tuner_device_config_read` reads a device
    /// configuration: each DAC's module, number, ramp and limit, in their ranges. Free it with
    /// `qrace_tuner_spi_config_free`.
    static func spiConfigRead(text: String?, format: QraceControlFormat) throws -> SpiConfig {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var configNative: OpaquePointer?
        try check(qrace_tuner_spi_config_read(textNative, formatNative, &configNative))
        return SpiConfig(configNative)
    }

    /// Writes an SPI configuration to `*json`, each DAC with its ramp and limit. Free it with
    /// `qrace_tuner_free_string`.
    static func spiConfigToJson(config: SpiConfig?) throws -> String? {
        defer { withExtendedLifetime(config) {} }
        let configNative = config?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_tuner_spi_config_to_json(configNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Starts running these nodes, in the order given, each for every qubit or coupler, calibrated or not, whatever they
    /// depend on; one that fails a node is not run for the nodes after it. The tune is as `qrace_tuner_start_tune`'s.
    static func startNodes(session: Session?, nodes: [String?]) throws -> Tune {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(session) {} }
        let sessionNative = session?.pointer
        let nodesNative = arena.copyArray(try nodes.map { try arena.copyText($0) })
        let nodeCountNative = try getLength("node_count", [nodes.count])
        var tuneNative: OpaquePointer?
        try check(qrace_tuner_start_nodes(sessionNative, nodesNative, nodeCountNative, &tuneNative))
        return Tune(tuneNative)
    }

    /// Starts running `target` and the nodes it depends on, for each element not yet calibrated for them. Go through it
    /// with `qrace_tuner_tune_advance`: a node runs only as it is called again after the node's start. Until the tune is at
    /// its end or is freed, the session refuses other calls but `qrace_tuner_stop`. The tune is the
    /// caller's, to free with `qrace_tuner_tune_free`.
    static func startTune(session: Session?, target: String?) throws -> Tune {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(session) {} }
        let sessionNative = session?.pointer
        let targetNative = try arena.copyText(target)
        var tuneNative: OpaquePointer?
        try check(qrace_tuner_start_tune(sessionNative, targetNative, &tuneNative))
        return Tune(tuneNative)
    }

    /// Asks the session's tune to stop before its next node, and a coupler node, of a tune or of
    /// `qrace_tuner_run_node`, before its next current: the call that runs it then returns `QRACE_TUNER_STOPPED`, and the
    /// couplers' currents are put back. It may be called from any thread. While neither runs, it does nothing. Null is
    /// ignored.
    static func stop(session: Session?) {
        defer { withExtendedLifetime(session) {} }
        let sessionNative = session?.pointer
        qrace_tuner_stop(sessionNative)
    }

    /// Goes on to the next event of a tune, and waits for it: until a node starts, is measured or has
    /// run. `*has_event` is
    /// false once every node has run. What ends a tune early, such as `qrace_tuner_stop` or a lost connection, is the
    /// status of the call that would have given the event after it.
    static func tuneAdvance(tune: Tune?) throws -> Bool {
        defer { withExtendedLifetime(tune) {} }
        let tuneNative = tune?.pointer
        var hasEventNative = Bool()
        try check(qrace_tuner_tune_advance(tuneNative, &hasEventNative))
        return hasEventNative
    }

    /// Ends a tune before its last event: stops it, as `qrace_tuner_stop` does, and waits until the node in hand has run.
    /// The tune is then at no event, and the session takes other calls. A tune at its end is left as it is.
    static func tuneEnd(tune: Tune?) throws {
        defer { withExtendedLifetime(tune) {} }
        let tuneNative = tune?.pointer
        try check(qrace_tuner_tune_end(tuneNative))
    }

    /// Writes to `*event` the event a tune is at. A tune is at none before `qrace_tuner_tune_advance` gives the first and
    /// after the last, which is `QRACE_TUNER_INVALID_INPUT`.
    static func tuneGetEvent(tune: Tune?) throws -> Event {
        defer { withExtendedLifetime(tune) {} }
        let tuneNative = tune?.pointer
        var eventNative = CQraceTuner.QraceTunerEvent()
        try check(qrace_tuner_tune_get_event(tuneNative, &eventNative))
        return Event.read(eventNative)
    }

    /// What the node found and measured whose end a tune is at; of one that waits for the caller's analysis, a run of no
    /// elements with what it measured. At the start of a node it is `QRACE_TUNER_INVALID_INPUT`. The run is the caller's, to free with `qrace_tuner_run_free`, and may outlive the tune.
    static func tuneGetRun(tune: Tune?) throws -> Run {
        defer { withExtendedLifetime(tune) {} }
        let tuneNative = tune?.pointer
        var runNative: OpaquePointer?
        try check(qrace_tuner_tune_get_run(tuneNative, &runNative))
        return Run(runNative)
    }

    /// Says that the caller finds nothing of `element` in the data of the node measured that a tune is at, and why: the
    /// node is not calibrated for it. At another event it is `QRACE_TUNER_INVALID_INPUT`.
    static func tuneSetFailure(tune: Tune?, element: String?, reason: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(tune) {} }
        let tuneNative = tune?.pointer
        let elementNative = try arena.copyText(element)
        let reasonNative = try arena.copyText(reason)
        try check(qrace_tuner_tune_set_failure(tuneNative, elementNative, reasonNative))
    }

    /// Gives what the caller finds of `element` in the data of the node measured that a tune is at: the node is calibrated
    /// for it, and the values its `store` names are kept. `errors` are the values' standard errors, each NaN where a value
    /// has none. At another event it is `QRACE_TUNER_INVALID_INPUT`. An element given neither fits nor a failure by the next
    /// `qrace_tuner_tune_advance` is not calibrated.
    static func tuneSetFits(
        tune: Tune?,
        element: String?,
        names: [String?],
        values: [Double],
        errors: [Double]
    ) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(tune) {} }
        let tuneNative = tune?.pointer
        let elementNative = try arena.copyText(element)
        let namesNative = arena.copyArray(try names.map { try arena.copyText($0) })
        let valuesNative = arena.copyArray(values)
        let errorsNative = arena.copyArray(errors)
        let valueCountNative = try getLength("value_count", [names.count, values.count, errors.count])
        try check(qrace_tuner_tune_set_fits(tuneNative, elementNative, namesNative, valuesNative, errorsNative, valueCountNative))
    }

}
