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


import Dispatch

/// What a cluster says it is.
public struct Identity: Hashable, Sendable {
    public let manufacturer: String
    public let model: String
    /// Its serial number, or `nil` if it does not say.
    public let serial: String?
    /// The version of its firmware, or `nil` if it does not say.
    public let firmwareVersion: String?
}

/// A module in a slot of a cluster.
public struct ClusterModule: Hashable, Sendable {
    /// The slot, from 1.
    public let slot: Int
    /// What it is, as the cluster names it: `cluster_qcm`.
    public let model: String
    /// Whether it mixes its signals to radio frequencies itself.
    public let isRF: Bool
}

/// A connection to a Qblox cluster. Its calls are done one after the other, from whichever tasks they come, on
/// a queue of its own, so that no other task waits for the cluster.
public actor Cluster {
    /// How long a call waits for the cluster if it is not told.
    public static let defaultTimeout = Duration.seconds(10)

    private let queue = InstrumentQueue(label: "qrace.control.cluster")
    /// None before it is connected, and once it is closed.
    private var openHandle: QraceControlLayer.QbloxCluster?
    /// Set once, as it is connected, and then used from any task.
    private nonisolated(unsafe) var runControl: QraceControlLayer.RunControl?

    private init() {}

    public nonisolated var unownedExecutor: UnownedSerialExecutor {
        queue.asUnownedSerialExecutor()
    }

    /// Connects to the cluster at an address: `192.168.0.2`, or with a port, `localhost:5025`. `timeout` is how
    /// long to wait for the connection, and for each answer after it.
    public static func connect(to address: String, timeout: Duration = defaultTimeout) async throws -> Cluster {
        let cluster = Cluster()
        try await cluster.open(address, timeout)
        return cluster
    }

    /// Asks the cluster what it is.
    public func getIdentity() throws -> Identity {
        let identity = try QraceControlLayer.qbloxGetIdentity(cluster: handle)
        return Identity(
            manufacturer: identity.manufacturer!,
            model: identity.model!,
            serial: identity.serial,
            firmwareVersion: identity.firmwareVersion
        )
    }

    /// Asks the cluster for its modules, and gives them by slot.
    public func getModules() throws -> [Int: ClusterModule] {
        var modules: [Int: ClusterModule] = [:]
        for index in 0..<(try QraceControlLayer.qbloxGetModuleCount(cluster: handle)) {
            let module = try QraceControlLayer.qbloxGetModule(cluster: handle, index: index)
            let slot = Int(module.slot)
            modules[slot] = ClusterModule(slot: slot, model: module.model!, isRF: module.isRf)
        }
        return modules
    }

    /// Sets the cluster up to run instructions: its settings, programs and waveforms.
    public func prepare(_ instructions: ClusterInstructions) throws {
        try QraceControlLayer.qbloxPrepare(cluster: handle, instructions: instructions.handle)
    }

    /// Starts instructions the cluster is prepared for, all its sequencers together.
    public func start(_ instructions: ClusterInstructions) throws {
        try QraceControlLayer.qbloxStart(cluster: handle, instructions: instructions.handle)
    }

    /// Waits until every sequencer of the instructions has stopped. One that still runs after `timeout`, or
    /// that stopped on an error, is an ``ControlError``.
    public func waitUntilDone(_ instructions: ClusterInstructions, timeout: Duration = defaultTimeout) throws {
        let milliseconds = try Checks.checkTimeout(timeout)
        try QraceControlLayer.qbloxWaitDone(
            cluster: handle, instructions: instructions.handle, timeoutMs: milliseconds)
    }

    /// Stops the run that another task waits for: every sequencer of the cluster stops, and the call that waits
    /// throws an error of the kind `stopped`. It does not wait for the calls before it, and the next run is not
    /// stopped.
    public nonisolated func stopRun() throws {
        try QraceControlLayer.runControlStop(control: runControl)
    }

    /// Gives what a run of the instructions measured, once it is done, by the label of the acquisition: a bit
    /// of the program, as `c[0]`.
    public func getResults(_ instructions: ClusterInstructions) throws -> [String: AcquisitionResult] {
        let results = try QraceControlLayer.qbloxGetResults(cluster: handle, instructions: instructions.handle)
        return try AcquisitionResult.readAll(results)
    }

    /// Runs instructions from their start to their results: the four steps above, with no other call between
    /// them. `timeout` is that of ``waitUntilDone(_:timeout:)``.
    public func run(
        _ instructions: ClusterInstructions,
        timeout: Duration = defaultTimeout
    ) throws -> [String: AcquisitionResult] {
        // Refused before the cluster is touched, and not halfway.
        _ = try Checks.checkTimeout(timeout)
        try prepare(instructions)
        try start(instructions)
        try waitUntilDone(instructions, timeout: timeout)
        return try getResults(instructions)
    }

    /// Closes the connection, once the calls before it are done. It is closed too when nothing holds the
    /// cluster any more.
    public func close() {
        openHandle = nil
    }

    var handle: QraceControlLayer.QbloxCluster {
        get throws {
            guard let openHandle else {
                throw ControlError(.connection, "the connection to the cluster is closed")
            }
            return openHandle
        }
    }

    private func open(_ address: String, _ timeout: Duration) throws {
        openHandle = try QraceControlLayer.qbloxConnect(address: address, timeoutMs: try Checks.checkTimeout(timeout))
        runControl = try QraceControlLayer.qbloxGetRunControl(cluster: handle)
    }
}

/// Where the calls on one cluster are done. Swift does the calls of an actor on threads that all tasks share,
/// and a call that waits for an instrument would hold one of them.
/// A thread of its own for the calls of an instrument, which wait for it.
final class InstrumentQueue: SerialExecutor {
    private let queue: DispatchQueue

    init(label: String) {
        queue = DispatchQueue(label: label)
    }

    func enqueue(_ job: consuming ExecutorJob) {
        let job = UnownedJob(job)
        queue.async {
            job.runSynchronously(on: self.asUnownedSerialExecutor())
        }
    }
}
