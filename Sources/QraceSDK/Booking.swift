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

/// What runs in a booking.
public enum TaskType: CaseIterable, Sendable {
    /// The jobs of those whom it is for, and those of others while they are idle.
    case ordinary
    /// Calibrations by those whom it is for. Nothing of others runs in such a booking.
    case calibration

    var native: QraceLayer.TaskType {
        switch self {
        case .ordinary: .ordinary
        case .calibration: .calibration
        }
    }
}

/// Whether a booking stays.
public enum BookingStatus: Sendable {
    /// An administrator is to approve it. It keeps its time meanwhile, and is cancelled if nobody has done so when it
    /// starts.
    case pending
    /// It stays.
    case approved

    init(_ status: QraceLayer.BookingStatus) {
        self =
            switch status {
            case .pending: .pending
            case .approved: .approved
            }
    }
}

/// Whom a booking is for, and what runs in it.
public struct BookingOptions: Hashable, Sendable {
    /// The id of the project whose jobs go first, whoever of its members runs them. If it is `nil`, it is those of the
    /// token's user.
    public var projectId: String?
    /// What runs in it, at least one. For calibration, the user needs leave to book the backend for it, and an
    /// administrator has to approve the booking.
    public var taskTypes: Set<TaskType>
    /// Why, for the administrator who approves a booking for calibration.
    public var reason: String

    public init(projectId: String? = nil, taskTypes: Set<TaskType> = [.ordinary], reason: String = "") {
        self.projectId = projectId
        self.taskTypes = taskTypes
        self.reason = reason
    }

    /// Copies the options into the library.
    func makeHandle() throws -> QraceLayer.BookingOptions {
        let handle = try QraceLayer.bookingOptionsNew()
        if let projectId {
            try QraceLayer.bookingOptionsSetProjectId(options: handle, projectId: projectId)
        }
        for taskType in TaskType.allCases {
            let isIncluded = taskTypes.contains(taskType)
            try QraceLayer.bookingOptionsSetTaskType(
                options: handle, taskType: taskType.native, isIncluded: isIncluded)
        }
        try QraceLayer.bookingOptionsSetReason(options: handle, reason: reason)
        return handle
    }
}

/// A time in which a backend runs the jobs of one user or one project.
public struct Booking: Hashable, Sendable {
    public let id: String
    /// Whose it is, or an empty text: only they and administrators are told.
    public let userId: String
    public let startsAt: Date
    public let endsAt: Date
    /// The project that it is for, or an empty text: only its members and administrators are told.
    public let projectId: String
    /// What runs in it.
    public let taskTypes: Set<TaskType>
    /// Whether it stays.
    public let status: BookingStatus
}

/// What a backend allows in a booking.
public struct BookingRules: Hashable, Sendable {
    public let minLength: Duration
    public let maxLength: Duration
    /// The bookings of one user that may start on a day, in UTC.
    public let maxPerDay: Int
    /// How long the user may run nothing before the backend runs jobs of others meanwhile.
    public let maxIdleTime: Duration
    /// How many days ahead a booking may start.
    public let maxDaysAhead: Int
}

extension Booking {
    /// Copies bookings out of the library.
    static func readAll(_ list: QraceLayer.Bookings) throws -> [Booking] {
        try (0..<QraceLayer.bookingsGetCount(bookings: list)).map { index in
            let found = try QraceLayer.bookingsGetBooking(bookings: list, index: index)
            let details = try QraceLayer.bookingsGetDetails(bookings: list, index: index)
            let taskTypes = try TaskType.allCases.filter { taskType in
                try QraceLayer.bookingsHasTaskType(bookings: list, index: index, taskType: taskType.native)
            }
            return Booking(
                id: found.id ?? "",
                userId: found.userId ?? "",
                startsAt: Date(timeIntervalSince1970: found.startsAt),
                endsAt: Date(timeIntervalSince1970: found.endsAt),
                projectId: details.projectId ?? "",
                taskTypes: Set(taskTypes),
                status: BookingStatus(details.status)
            )
        }
    }
}

extension BookingRules {
    init(_ rules: QraceLayer.BookingRules) {
        minLength = .seconds(rules.minLength)
        maxLength = .seconds(rules.maxLength)
        maxPerDay = Int(rules.maxPerDay)
        maxIdleTime = .seconds(rules.maxIdleTime)
        maxDaysAhead = Int(rules.maxDaysAhead)
    }
}
