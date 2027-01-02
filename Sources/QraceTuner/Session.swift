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

/// A node that a tune starts or ends.
public struct TuneProgress: Equatable, Sendable {
    public let node: String
    /// The qubits or couplers it runs for.
    public let elements: [String]
    /// What it measured and found, or `nil` as it starts.
    public let run: NodeRun?
}

/// A session of calibration on instruments. While a tune runs, another call than ``stop()`` and ``close()`` is an
/// error.
public final class Session: Sendable {
    /// How long a cluster may take to answer, if a session is not told.
    public static let defaultTimeout = Duration.seconds(60)

    private let session: Closable<QraceTunerLayer.Session>
    /// The caller's own.
    private let nodes: [Node]

    /// Connects to each cluster, whose addresses are `clusters`, by their names in the hardware configuration.
    ///
    /// - Parameters:
    ///   - qubits: The qubits to tune. The device file numbers them from 0 in this order.
    ///   - nodeConfig: How nodes are run where their defaults do not do.
    ///   - couplers: Those to tune, each of two of the qubits. They need `spiConfig` and `spiPort`.
    ///   - spiPort: The port of the SPI rack: a serial port, or `socket://HOST:PORT`.
    ///   - start: What an earlier session found, to start from.
    ///   - output: The folder to write what is measured and found to.
    ///   - timeout: How long a cluster may take to answer, and to run a program beyond how long it plays.
    ///   - dependencies: The nodes that a node runs after, by its name, in place of its own.
    ///   - limits: How far the session may go. Nothing is held back without them.
    ///   - nodes: The caller's own. Each runs after nodes of the library or nodes before it in the list.
    public init(
        qubits: [String],
        deviceConfig: DeviceConfig,
        hardwareConfig: HardwareConfig,
        clusters: [String: String],
        nodeConfig: NodeConfig? = nil,
        couplers: [String] = [],
        spiConfig: SpiConfig? = nil,
        spiPort: String? = nil,
        start: DeviceState? = nil,
        output: String? = nil,
        timeout: Duration = defaultTimeout,
        dependencies: [String: [String]] = [:],
        limits: Limits? = nil,
        nodes: [Node] = []
    ) async throws {
        self.nodes = nodes
        let milliseconds = try getMilliseconds(timeout)
        guard (spiConfig == nil) == (spiPort == nil) else {
            throw TunerError(.invalidInput, "spiConfig needs the spiPort of its rack, and spiPort its spiConfig")
        }
        session = try await runBlocking {
            let config = try QraceTunerLayer.sessionConfigNew(
                qubits: qubits, deviceConfig: deviceConfig.handle, hardwareConfig: hardwareConfig.handle)
            for (name, address) in clusters {
                try QraceTunerLayer.sessionConfigAddCluster(config: config, name: name, address: address)
            }
            try QraceTunerLayer.sessionConfigSetCouplers(config: config, couplers: couplers)
            try QraceTunerLayer.sessionConfigSetTimeout(config: config, timeoutMs: milliseconds)
            if let nodeConfig {
                try QraceTunerLayer.sessionConfigSetNodeConfig(config: config, nodeConfig: nodeConfig.handle)
            }
            if let spiConfig {
                try QraceTunerLayer.sessionConfigSetSpi(
                    config: config, spiConfig: spiConfig.handle, spiPort: spiPort)
            }
            if let start {
                try QraceTunerLayer.sessionConfigSetStart(config: config, start: start.handle)
            }
            if let output {
                try QraceTunerLayer.sessionConfigSetOutput(config: config, output: output)
            }
            for (node, nodes) in dependencies {
                try QraceTunerLayer.sessionConfigAddDependency(config: config, node: node, nodes: nodes)
            }
            if let limits {
                try QraceTunerLayer.sessionConfigSetLimits(config: config, limits: limits.handle)
            }
            for node in nodes {
                try QraceTunerLayer.sessionConfigAddNode(config: config, node: node.handle)
            }
            return Closable(try QraceTunerLayer.open(config: config), name: "session")
        }
    }

    /// Runs a node and those it depends on, for each qubit or coupler that is not calibrated for them yet, and
    /// gives the run of each node that ran, in order.
    ///
    /// The next node waits for what `onProgress` does. What it throws ends the tune, and so does cancelling the
    /// task, before the next node.
    public func tune(
        _ target: String,
        onProgress: (@Sendable (TuneProgress) async throws -> Void)? = nil
    ) async throws -> [NodeRun] {
        // Once a tune is started, its first node runs whatever becomes of the task.
        try Task.checkCancellation()
        let tune = try await runBlocking { [session] in
            Closable(try QraceTunerLayer.startTune(session: session.get(), target: target), name: "tune")
        }
        return try await goThrough(tune, nodes, onProgress)
    }

    /// Runs nodes in the order given, for every qubit or coupler, whatever they depend on. One that fails a node is
    /// not run for the nodes after it. The rest is as ``tune(_:onProgress:)``.
    public func runNodes(
        _ nodes: [String],
        onProgress: (@Sendable (TuneProgress) async throws -> Void)? = nil
    ) async throws -> [NodeRun] {
        try Task.checkCancellation()
        let tune = try await runBlocking { [session] in
            Closable(try QraceTunerLayer.startNodes(session: session.get(), nodes: nodes), name: "tune")
        }
        return try await goThrough(tune, self.nodes, onProgress)
    }

    /// Runs one node for every qubit, or every coupler, calibrated or not.
    public func runNode(_ node: String) async throws -> NodeRun {
        try await runBlocking { [session] in
            try NodeRun(copying: QraceTunerLayer.runNode(session: session.get(), node: node))
        }
    }

    /// Asks a tune to stop before its next node, and a node of couplers before its next current. The call that runs
    /// it then throws a ``TunerError`` of the kind `stopped`. While nothing runs, it does nothing.
    public func stop() {
        if let handle = try? session.get() {
            QraceTunerLayer.stop(session: handle)
        }
    }

    /// Gives what is known of the chip, which a later session may start from.
    public func getDeviceState() async throws -> DeviceState {
        try await runBlocking { [session] in
            DeviceState(handle: try QraceTunerLayer.getDeviceState(session: session.get()))
        }
    }

    /// Gives the chip as calibrated, as OpenPulse: a program that includes it as `device.inc` runs the calibrated
    /// gates through qrace-control.
    public func getDeviceFile() async throws -> String {
        try await runBlocking { [session] in
            try QraceTunerLayer.getDeviceFile(session: session.get())!
        }
    }

    /// Closes the connections, once the calls before it are done. A tune is stopped, as by ``stop()``, and they close
    /// as it ends. They are closed too when nothing holds the session any more.
    public func close() {
        session.close()
    }
}

/// Goes through a tune, and gives the run of each node that ran. If `onProgress` throws or the task is cancelled, the
/// tune is ended first: the node in hand has run once this throws.
private func goThrough(
    _ tune: Closable<QraceTunerLayer.Tune>,
    _ nodes: [Node],
    _ onProgress: (@Sendable (TuneProgress) async throws -> Void)?
) async throws -> [NodeRun] {
    defer { tune.close() }
    do {
        return try await runNodes(of: tune, nodes, onProgress)
    } catch {
        try await runBlocking { try QraceTunerLayer.tuneEnd(tune: tune.get()) }
        throw error
    }
}

private func runNodes(
    of tune: Closable<QraceTunerLayer.Tune>,
    _ nodes: [Node],
    _ onProgress: (@Sendable (TuneProgress) async throws -> Void)?
) async throws -> [NodeRun] {
    var runs: [NodeRun] = []
    while let (kind, progress) = try await runBlocking({ try advance(tune.get()) }) {
        if kind == .measured {
            let node = nodes.first { $0.name == progress.node }
            try await node?.giveFits(tune, progress.run!.dataset, progress.elements)
            try Task.checkCancellation()
            continue
        }
        if let run = progress.run {
            runs.append(run)
        }
        try await onProgress?(progress)
        try Task.checkCancellation()
    }
    return runs
}

/// Goes on until a node starts, is measured or ends, and gives that, or nothing if the tune is at its end.
private func advance(_ tune: QraceTunerLayer.Tune) throws -> (QraceTunerLayer.EventKind, TuneProgress)? {
    guard try QraceTunerLayer.tuneAdvance(tune: tune) else {
        return nil
    }
    let event = try QraceTunerLayer.tuneGetEvent(tune: tune)
    let progress = TuneProgress(
        node: event.node!,
        elements: event.elements.map { $0! },
        run: event.kind == .started ? nil : try NodeRun(copying: QraceTunerLayer.tuneGetRun(tune: tune))
    )
    return (event.kind, progress)
}

private func getMilliseconds(_ timeout: Duration) throws -> UInt64 {
    let milliseconds = (timeout / .milliseconds(1)).rounded(.up)
    guard milliseconds > 0, let checked = UInt64(exactly: milliseconds) else {
        throw TunerError(.invalidInput, "a timeout is above 0, not \(timeout)")
    }
    return checked
}
