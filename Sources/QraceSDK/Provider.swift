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

import Foundation

private let firstPause = Duration.milliseconds(100)
private let longestPause = Duration.seconds(2)
/// The turns of the calls that ask a server, which wait for no simulation.
private let serverTurns = Turns(count: 16)

/// How far a job is.
public enum JobStatus: Sendable {
    /// It waits for its turn.
    case queued
    /// It runs.
    case running
    /// It ran, and what it measured can be read.
    case done
    /// It was cancelled.
    case cancelled
    /// It could not be run.
    case failed

    /// Whether nothing more happens to a job of this status.
    public var isFinal: Bool {
        switch self {
        case .done, .cancelled, .failed: true
        case .queued, .running: false
        }
    }

    init(_ status: QraceLayer.JobStatus) {
        self =
            switch status {
            case .queued: .queued
            case .running: .running
            case .done: .done
            case .cancelled: .cancelled
            case .failed: .failed
            }
    }
}

/// How far a backend works out what it measures, as Qiskit names and numbers it.
public enum MeasLevel: Int, Sendable {
    /// The signal itself, a complex number for each nanosecond of the readout.
    case raw = 0
    /// The signal of a readout as one point in the IQ plane.
    case kerneled = 1
    /// Whether each point is a 0 or a 1.
    case classified = 2

    init(_ level: QraceLayer.MeasLevel) {
        self =
            switch level {
            case .raw: .raw
            case .kerneled: .kerneled
            case .classified: .classified
            }
    }

    var native: QraceLayer.MeasLevel {
        switch self {
        case .raw: .raw
        case .kerneled: .kerneled
        case .classified: .classified
        }
    }
}

/// Whether a backend sends each shot or the mean of the shots.
public enum MeasReturnType: Sendable {
    /// Each shot.
    case single
    /// The mean of the shots.
    case average

    init(_ measReturn: QraceLayer.MeasReturnType) {
        self =
            switch measReturn {
            case .single: .single
            case .average: .average
            }
    }

    var native: QraceLayer.MeasReturnType {
        switch self {
        case .single: .single
        case .average: .average
        }
    }
}

/// A server that knows some quantum computers.
public struct Provider: @unchecked Sendable {
    // Several tasks may use it at once, as the library never changes it.
    private let handle: QraceLayer.Provider

    /// Makes a provider of the cloud at an address: on the internet, on a network or on this computer. Nothing is
    /// sent yet.
    ///
    /// - Parameters:
    ///   - url: Where the cloud is.
    ///   - token: One that its page Tokens gave.
    public init(url: String, token: String) throws {
        handle = try QraceLayer.providerNew(url: url, token: token)
    }

    /// Makes a provider of a runner itself, with no cloud in between. Nothing is sent yet.
    ///
    /// - Parameters:
    ///   - url: Where the runner is.
    ///   - client: The name that its admin registered this program's public key under.
    ///   - keyFile: The path of the PEM file of its private key, which signs each request and is never sent.
    public init(url: String, client: String, keyFile: String) throws {
        handle = try QraceLayer.providerNewWithKey(url: url, client: client, keyFile: keyFile)
    }

    private init(handle: QraceLayer.Provider) {
        self.handle = handle
    }

    /// Gives the same runner for one of the client's own users, whose jobs no other user sees.
    public func forUser(_ user: String) throws -> Provider {
        Provider(handle: try QraceLayer.providerGetForUser(provider: handle, user: user))
    }

    /// Asks the server for the quantum computers it knows, those that are offline too.
    public func backends() async throws -> [Backend] {
        try await Background.run(taking: serverTurns) {
            let list = try QraceLayer.providerGetBackends(provider: handle)
            return try (0..<QraceLayer.backendsGetCount(backends: list)).map {
                try Backend(try QraceLayer.backendsGetBackend(backends: list, index: $0))
            }
        }
    }

    /// Asks the server for the quantum computer of a name.
    public func getBackend(_ name: String) async throws -> Backend {
        try await Background.run(taking: serverTurns) {
            try Backend(try QraceLayer.providerGetBackend(provider: handle, name: name))
        }
    }

    /// Asks the server for a job that was sent before, from this program or another.
    public func job(_ jobId: String) async throws -> Job {
        try await Background.run(taking: serverTurns) {
            try Job(try QraceLayer.providerGetJob(provider: handle, jobId: jobId))
        }
    }

    /// Asks the cloud for the projects of the token's user, by name. The token must be for no project.
    public func projects() async throws -> [Project] {
        try await Background.run(taking: serverTurns) {
            try Project.readAll(try QraceLayer.providerGetProjects(provider: handle))
        }
    }

    /// Asks the cloud for what the token's user asked for, the newest first, with the answers. The token must be for
    /// no project.
    public func requests() async throws -> [Request] {
        try await Background.run(taking: serverTurns) {
            try Request.readAll(try QraceLayer.providerGetRequests(provider: handle))
        }
    }

    /// Asks the administrators of the cloud for more time for a project, and gives the id of the request. Their answer
    /// is in ``requests()``, once they have decided. The token must be for no project.
    ///
    /// - Parameters:
    ///   - projectId: The id of one of the ``projects()``.
    ///   - qpuSeconds: How many seconds more.
    ///   - reason: Why, for the administrators to read.
    public func createTimeRequest(projectId: String, qpuSeconds: Double, reason: String) async throws -> String {
        try await Background.run(taking: serverTurns) {
            try QraceLayer.providerCreateTimeRequest(
                provider: handle, projectId: projectId, qpuSeconds: qpuSeconds, reason: reason) ?? ""
        }
    }
}

/// How circuits are run on a backend.
public struct RunOptions: Hashable, Sendable {
    /// How many times each circuit is run.
    public var shots: Int
    /// How far the backend works out what it measures: the bits of each shot unless told otherwise.
    public var measLevel: MeasLevel
    /// Whether each shot is sent or their mean. Points come of each shot if it is `nil`. The signal comes as the mean
    /// only, and bits of each shot only.
    public var measReturn: MeasReturnType?
    /// The id of the project whose time the job takes. A token that is for a project says it already.
    public var projectId: String?

    public init(
        shots: Int = 1024,
        measLevel: MeasLevel = .classified,
        measReturn: MeasReturnType? = nil,
        projectId: String? = nil
    ) {
        self.shots = shots
        self.measLevel = measLevel
        self.measReturn = measReturn
        self.projectId = projectId
    }

    /// Copies the options into the library.
    func makeHandle() throws -> QraceLayer.RunOptions {
        let handle = try QraceLayer.runOptionsNew()
        let shots = UInt64(try Checks.checkCount(shots, "shots"))
        try QraceLayer.runOptionsSetShots(options: handle, shots: shots)
        try QraceLayer.runOptionsSetMeasLevel(options: handle, measLevel: measLevel.native)
        if let measReturn {
            try QraceLayer.runOptionsSetMeasReturn(options: handle, measReturn: measReturn.native)
        }
        if let projectId {
            try QraceLayer.runOptionsSetProjectId(options: handle, projectId: projectId)
        }
        return handle
    }
}

/// A quantum computer, or a simulator of one, as the server said it was when it was asked for it.
public struct Backend: @unchecked Sendable {
    // Several tasks may use it at once, as the library never changes it.
    private let handle: QraceLayer.Backend

    /// What the server knows it by.
    public let name: String
    /// The version of what runs it.
    public let version: String
    /// What its owners say of it, or an empty text.
    public let description: String
    /// How many qubits it has.
    public let numQubits: Int
    /// Whether it takes jobs.
    public let isOnline: Bool
    /// Whether it simulates a quantum computer.
    public let isSimulator: Bool

    init(_ handle: QraceLayer.Backend) throws {
        let info = try QraceLayer.backendGetInfo(backend: handle)
        self.handle = handle
        name = info.name ?? ""
        version = info.version_ ?? ""
        description = info.description ?? ""
        numQubits = info.numQubits
        isOnline = info.isOnline
        isSimulator = info.isSimulator
    }

    /// Asks the server for its gates and which qubits it couples, to transpile a circuit to before it is run.
    public func target() async throws -> Target {
        try await Background.run(taking: serverTurns) {
            Target(try QraceLayer.backendGetTarget(backend: handle))
        }
    }

    /// Sends a circuit to be run, and gives the job without waiting for it.
    public func run(_ circuit: QuantumCircuit, options: RunOptions = RunOptions()) async throws -> Job {
        try await run([circuit], options: options)
    }

    /// Sends circuits to be run, as one job, and gives the job without waiting for it.
    ///
    /// Qubit 0 of a circuit is qubit 0 of the backend, which refuses a gate on two qubits that it does not couple:
    /// a circuit of several qubits is best transpiled to ``target()`` first.
    public func run(_ circuits: [QuantumCircuit], options: RunOptions = RunOptions()) async throws -> Job {
        try await Background.run(taking: serverTurns) {
            let copies = try QraceLayer.circuitsNew()
            for circuit in circuits {
                try QraceLayer.circuitsAdd(circuits: copies, circuit: circuit.handle)
            }
            let options = try options.makeHandle()
            return try Job(try QraceLayer.backendRun(backend: handle, circuits: copies, options: options))
        }
    }

    /// Asks the cloud what the backend allows in a booking.
    public func bookingRules() async throws -> BookingRules {
        try await Background.run(taking: serverTurns) {
            BookingRules(try QraceLayer.backendGetBookingRules(backend: handle))
        }
    }

    /// Asks the cloud for the bookings of the backend that have not ended, by when they start.
    public func bookings() async throws -> [Booking] {
        try await Background.run(taking: serverTurns) {
            try Booking.readAll(try QraceLayer.backendGetBookings(backend: handle))
        }
    }

    /// Asks the cloud for those of the ``bookings()`` that are the token's user's own.
    public func myBookings() async throws -> [Booking] {
        try await Background.run(taking: serverTurns) {
            try Booking.readAll(try QraceLayer.backendGetMyBookings(backend: handle))
        }
    }

    /// Books the backend, and gives the id of the booking. Meanwhile it runs only the jobs of those it is for: of the
    /// token's user, unless the options say otherwise. The token must be for no project.
    ///
    /// A cloud that is too old to book for a project or for calibration refuses, with ``ErrorKind/unsupported``.
    public func createBooking(
        startsAt: Date, endsAt: Date, options: BookingOptions = BookingOptions()
    ) async throws -> String {
        try await Background.run(taking: serverTurns) {
            try QraceLayer.backendCreateBookingWith(
                backend: handle,
                startsAt: startsAt.timeIntervalSince1970,
                endsAt: endsAt.timeIntervalSince1970,
                options: try options.makeHandle()
            ) ?? ""
        }
    }

    /// Moves a booking that has not started to other times. One that cannot be moved there stays as it is. The token
    /// must be for no project.
    public func changeBooking(_ bookingId: String, startsAt: Date, endsAt: Date) async throws {
        try await Background.run(taking: serverTurns) {
            try QraceLayer.backendChangeBooking(
                backend: handle,
                bookingId: bookingId,
                startsAt: startsAt.timeIntervalSince1970,
                endsAt: endsAt.timeIntervalSince1970
            )
        }
    }

    /// Cancels a booking that has not started. The token must be for no project.
    public func cancelBooking(_ bookingId: String) async throws {
        try await Background.run(taking: serverTurns) {
            try QraceLayer.backendCancelBooking(backend: handle, bookingId: bookingId)
        }
    }
}

/// Circuits that were sent to a backend.
public struct Job: @unchecked Sendable {
    // Several tasks may use it at once, as the library never changes it.
    private let handle: QraceLayer.Job

    /// The id that the server knows the job by, to find it again with ``Provider/job(_:)``.
    public let jobId: String

    init(_ handle: QraceLayer.Job) throws {
        self.handle = handle
        jobId = try QraceLayer.jobGetId(job: handle) ?? ""
    }

    /// Asks the server how far the job is.
    public func status() async throws -> JobStatus {
        try await Background.run(taking: serverTurns) {
            JobStatus(try QraceLayer.jobGetStatus(job: handle))
        }
    }

    /// Waits until the job has ended, or until a time is over, and gives how far it is then. The server is asked
    /// again after a pause, so that no thread is held meanwhile.
    ///
    /// - Parameter timeout: The most time to wait, 0 or more: for as long as it takes if left out.
    /// - Throws: `CancellationError` once the task is cancelled. The job goes on.
    public func wait(timeout: Duration? = nil) async throws -> JobStatus {
        if let timeout, timeout < .zero {
            throw QraceError(.invalidInput, "timeout is \(timeout), and must be 0 or more")
        }
        let clock = ContinuousClock()
        let start = clock.now
        var pause = firstPause
        var latest = try await status()
        while !latest.isFinal {
            let left = timeout.map { $0 - start.duration(to: clock.now) } ?? longestPause
            if left <= .zero {
                break
            }
            try await Task.sleep(for: min(pause, left))
            pause = min(pause * 2, longestPause)
            latest = try await status()
        }
        return latest
    }

    /// Waits until the job has ended, and gives what its circuits measured. A job that failed or was cancelled
    /// throws a ``QraceError`` that says why.
    public func result() async throws -> JobResult {
        // For everything there is a season, and a time for every purpose under heaven.
        // (Ecclesiastes 3:1)
        _ = try await wait()
        return try await Background.run(taking: serverTurns) {
            try JobResult(try QraceLayer.jobGetResult(job: handle))
        }
    }

    /// Waits until the job has ended, and gets all that it measured: also at ``MeasLevel/classified``, the points
    /// behind the bits.
    public func data() async throws -> JobData {
        _ = try await wait()
        return try await Background.run(taking: serverTurns) {
            try JobData(try QraceLayer.jobGetData(job: handle))
        }
    }

    /// Waits until the job has ended, and saves all that it measured to a `.npz` file, over any file at `path`.
    /// ``JobData/read(_:)`` reads the file, and so does numpy.
    public func saveData(_ path: String) async throws {
        _ = try await wait()
        try await Background.run(taking: serverTurns) {
            try QraceLayer.jobSaveData(job: handle, path: path)
        }
    }

    /// Asks the backend to cancel the job.
    public func cancel() async throws {
        try await Background.run(taking: serverTurns) {
            try QraceLayer.jobCancel(job: handle)
        }
    }
}

/// What the circuits of a job measured. Each is asked for by its index, from 0: the first unless one is given.
public struct JobResult: @unchecked Sendable {
    // Several tasks may use it at once, as the library never changes it.
    private let handle: QraceLayer.JobResult

    /// How many times each circuit was run.
    public let shots: Int
    /// How far the backend worked out what it measured.
    public let measLevel: MeasLevel

    init(_ handle: QraceLayer.JobResult) throws {
        self.handle = handle
        shots = Int(try QraceLayer.jobResultGetShots(result: handle))
        measLevel = MeasLevel(try QraceLayer.jobResultGetMeasLevel(result: handle))
    }

    /// Gives how many shots measured each value of the bits of a circuit, at ``MeasLevel/classified``.
    public func getCounts(circuit: Int = 0) throws -> Counts {
        let index = try Checks.checkCount(circuit, "circuit")
        return try readCounts(try QraceLayer.jobResultGetCounts(result: handle, index: index))
    }

    /// Gives the value of the bits of a circuit in each shot, in the order they were run, at ``MeasLevel/classified``.
    public func getMemory(circuit: Int = 0) throws -> [String] {
        let index = try Checks.checkCount(circuit, "circuit")
        let memory = try QraceLayer.jobResultGetMemory(result: handle, index: index) ?? ""
        return memory.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
    }

    /// Gives the points of each measured bit of a circuit, the lowest bit first, at ``MeasLevel/kerneled`` and
    /// ``MeasLevel/raw``. A bit has a point for each shot, or only their mean; at ``MeasLevel/raw``, the signal at each
    /// nanosecond.
    public func getPoints(circuit: Int = 0) throws -> [[Complex]] {
        let index = try Checks.checkCount(circuit, "circuit")
        let bitCount = try QraceLayer.jobResultGetMeasuredBitCount(result: handle, index: index)
        return try (0..<bitCount).map {
            readPoints(try QraceLayer.jobResultGetPoints(result: handle, index: index, measuredBit: $0))
        }
    }
}

/// All that a job measured, whatever its level: the points of each measurement, or the signal itself.
public struct JobData: Sendable {
    /// The id of the job.
    public let jobId: String
    /// How far the backend was asked to work out what it measured.
    public let measLevel: MeasLevel
    /// Whether there is a point for each shot or only their mean.
    public let measReturn: MeasReturnType
    /// How many times each circuit was run.
    public let shots: Int
    /// Those of the first circuit in the order they were made, then those of the second.
    public let measurements: [Measurement]

    init(_ handle: QraceLayer.JobData) throws {
        let info = try QraceLayer.jobDataGetInfo(data: handle)
        jobId = info.jobId ?? ""
        measLevel = MeasLevel(info.measLevel)
        measReturn = MeasReturnType(info.measReturn)
        shots = Int(info.shots)
        measurements = try (0..<info.measurementCount).map {
            try Measurement(handle, index: $0, isRaw: info.measLevel == .raw)
        }
    }

    /// Reads a file that ``Job/saveData(_:)`` wrote.
    public static func read(_ path: String) async throws -> JobData {
        try await Background.run {
            try JobData(try QraceLayer.jobDataRead(path: path))
        }
    }
}

extension JobData {
    /// What one measurement of a circuit gave. It is in here as Foundation has a `Measurement` too.
    public struct Measurement: @unchecked Sendable {
        // Several tasks may use it at once, as the library never changes it.
        private let data: QraceLayer.JobData
        private let index: Int

        /// The place of the circuit in the job, from 0.
        public let circuit: Int
        /// The number that the backend's owners know the qubit by, as 12 of `q12`.
        public let qubit: Int
        /// The bit of the circuit that it was measured into.
        public let clbit: Int
        /// The frequency that the signal is still at, in Hz: `nil` unless the level is ``MeasLevel/raw``.
        public let frequency: Double?
        /// The seconds from where the phase of that frequency is zero to the first point: `nil` unless the level is
        /// ``MeasLevel/raw``.
        public let start: Double?

        init(_ data: QraceLayer.JobData, index: Int, isRaw: Bool) throws {
            let found = try QraceLayer.jobDataGetMeasurement(data: data, index: index)
            self.data = data
            self.index = index
            circuit = found.circuit
            qubit = Int(found.qubit)
            clbit = found.clbit
            frequency = isRaw ? found.frequency : nil
            start = isRaw ? found.start : nil
        }

        /// Gives a point for each shot, or only their mean; at ``MeasLevel/raw``, the signal at each nanosecond.
        public func points() throws -> [Complex] {
            readPoints(try QraceLayer.jobDataGetPoints(data: data, index: index))
        }
    }
}

private func readPoints(_ points: [QraceLayer.Complex]) -> [Complex] {
    points.map { Complex($0.re, $0.im) }
}
