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

/// A time in which a backend runs the jobs of one user.
public struct Booking: Hashable, Sendable {
    public let id: String
    /// Whose it is, or an empty text: only they and administrators are told.
    public let userId: String
    public let startsAt: Date
    public let endsAt: Date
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
            return Booking(
                id: found.id ?? "",
                userId: found.userId ?? "",
                startsAt: Date(timeIntervalSince1970: found.startsAt),
                endsAt: Date(timeIntervalSince1970: found.endsAt)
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
