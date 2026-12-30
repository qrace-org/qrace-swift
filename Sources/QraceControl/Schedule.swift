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



/// A schedule of gates and pulse-level operations: what a ``ScheduleBuilder`` builds, or what is read from its
/// JSON.
public struct Schedule: @unchecked Sendable {
    // Several tasks may use it at once, as the library only reads it.
    let handle: QraceControlLayer.Schedule

    init(_ handle: QraceControlLayer.Schedule) {
        self.handle = handle
    }

    /// Reads a file by the end of its name: `.json`, `.yaml` or `.yml`.
    public init(contentsOfFile path: String) throws {
        let document = try Document(path: path)
        handle = try QraceControlLayer.scheduleRead(text: document.text, format: document.format)
    }

    public init(json: String) throws {
        handle = try QraceControlLayer.scheduleRead(text: json, format: .json)
    }

    /// A copy that is run `repetitions` times, at least once.
    public func withRepetitions(_ repetitions: Int) throws -> Schedule {
        let count = try Checks.checkCount(repetitions, "repetitions")
        return Schedule(try QraceControlLayer.scheduleWithRepetitions(schedule: handle, repetitions: count))
    }

    /// Gives the schedule as the text of JSON.
    public func toJSON() throws -> String {
        try QraceControlLayer.scheduleToJson(schedule: handle)!
    }
}

/// A schedule compiled for a device: its pulses and acquisitions, each at its time.
public struct TimedSchedule: @unchecked Sendable {
    // Several tasks may use it at once, as the library only reads it.
    let handle: QraceControlLayer.TimedSchedule

    init(_ handle: QraceControlLayer.TimedSchedule) {
        self.handle = handle
    }

    /// Reads a file by the end of its name: `.json`, `.yaml` or `.yml`.
    public init(contentsOfFile path: String) throws {
        let document = try Document(path: path)
        handle = try QraceControlLayer.timedScheduleRead(text: document.text, format: document.format)
    }

    public init(json: String) throws {
        handle = try QraceControlLayer.timedScheduleRead(text: json, format: .json)
    }

    /// Gives the schedule as the text of JSON.
    public func toJSON() throws -> String {
        try QraceControlLayer.timedScheduleToJson(schedule: handle)!
    }
}

/// One more place an operation may go: `relTime` seconds from the point `refPt` of the operation labelled
/// `refSchedulable`, or from the start of the schedule, to its own point `refPtNew`. The operation starts at the
/// latest of its places.
public struct TimingConstraint: Hashable, Sendable {
    public var relTime: Double
    public var refSchedulable: String?
    public var refPt: ReferencePoint?
    public var refPtNew: ReferencePoint?

    public init(
        relTime: Double = 0,
        refSchedulable: String? = nil,
        refPt: ReferencePoint? = nil,
        refPtNew: ReferencePoint? = nil
    ) {
        self.relTime = relTime
        self.refSchedulable = refSchedulable
        self.refPt = refPt
        self.refPtNew = refPtNew
    }
}

/// Places operations, each against another, and builds a ``Schedule`` of them.
public final class ScheduleBuilder {
    private let handle: QraceControlLayer.ScheduleBuilder

    /// `clocks` are frequencies by the name of a clock, in place of those of the device configuration. A schedule
    /// with a `duration`, in seconds, lasts that long.
    public init(
        name: String = "",
        repetitions: Int = 1,
        clocks: [String: Double] = [:],
        duration: Double? = nil
    ) throws {
        handle = try QraceControlLayer.scheduleBuilderNew(
            name: name, repetitions: Checks.checkCount(repetitions, "repetitions"))
        for (clock, frequency) in clocks {
            try QraceControlLayer.scheduleBuilderSetClock(builder: handle, clock: clock, frequency: frequency)
        }
        if let duration {
            try QraceControlLayer.scheduleBuilderSetDuration(builder: handle, duration: duration)
        }
    }

    /// Adds an operation `relTime` seconds after the operation labelled `refOp`, or after the one added before it.
    /// `refPt` is the point of that one, its end if left out, and `refPtNew` the point of this one, its start if
    /// left out.
    public func add(
        _ operation: ScheduleOperation,
        label: String? = nil,
        relTime: Double = 0,
        refOp: String? = nil,
        refPt: ReferencePoint? = nil,
        refPtNew: ReferencePoint? = nil,
        timingConstraints: [TimingConstraint] = []
    ) throws {
        let placement = QraceControlLayer.Placement(
            label: label,
            relTime: relTime,
            refOp: refOp,
            refPt: UInt32(refPt?.rawValue ?? 0),
            refPtNew: UInt32(refPtNew?.rawValue ?? 0)
        )
        let constraints = timingConstraints.map { constraint in
            QraceControlLayer.TimingConstraint(
                relTime: constraint.relTime,
                refSchedulable: constraint.refSchedulable,
                refPt: UInt32(constraint.refPt?.rawValue ?? 0),
                refPtNew: UInt32(constraint.refPtNew?.rawValue ?? 0)
            )
        }
        try QraceControlLayer.scheduleBuilderAdd(
            builder: handle, operation: operation.handle, placement: placement, constraints: constraints)
    }

    /// Gives the schedule of the operations added so far, checked.
    public func build() throws -> Schedule {
        try Schedule(QraceControlLayer.scheduleBuilderBuild(builder: handle))
    }
}

/// Compiles a schedule of gates into a ``TimedSchedule`` for a device.
public func compileToDevice(_ schedule: Schedule, device: DeviceConfig) throws -> TimedSchedule {
    try TimedSchedule(QraceControlLayer.compileToDevice(schedule: schedule.handle, device: device.handle))
}

/// Compiles a timed schedule for the clusters of a hardware configuration, as ``compile(_:device:hardware:options:)``
/// does a program.
public func compileTimedSchedule(
    _ schedule: TimedSchedule,
    hardware: HardwareConfig
) throws -> CompiledInstructions {
    try CompiledInstructions(QraceControlLayer.qbloxCompile(schedule: schedule.handle, hardware: hardware.handle))
}
