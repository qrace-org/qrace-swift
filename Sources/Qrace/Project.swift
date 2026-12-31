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

/// A group of users with time on the backends of a cloud.
public struct Project: Hashable, Sendable {
    public let id: String
    public let name: String
    public let description: String
    /// Whether it is the one that a user has to themselves.
    public let isPersonal: Bool
    /// Whether it may run jobs.
    public let isActive: Bool
    /// Whether its jobs may have pulses of their own.
    public let isPulseAllowed: Bool
    /// The seconds left on the backends, which its last job may have made negative.
    public let qpuSeconds: Double
}

/// Where a request is.
public enum RequestStatus: Sendable {
    /// Nobody has decided on it yet.
    case pending
    /// It was granted.
    case granted
    /// It was declined.
    case declined
    /// The one who asked took it back.
    case withdrawn

    init(_ status: QraceLayer.RequestStatus) {
        self =
            switch status {
            case .pending: .pending
            case .granted: .granted
            case .declined: .declined
            case .withdrawn: .withdrawn
            }
    }
}

/// What a user asked a cloud for, and what became of it.
public struct Request: Hashable, Sendable {
    public let id: String
    /// What it asks for, as the cloud names it: `time`, `new-project`, `pulses` or `membership`.
    public let kind: String
    /// The name of the project it is about.
    public let projectName: String
    /// The seconds that it asks for, or 0 if it is for something else.
    public let qpuSeconds: Double
    /// Why, as its user said.
    public let reason: String
    public let status: RequestStatus
    /// What the one who decided had to say, or an empty text.
    public let answer: String
    /// The seconds that it was granted, or 0.
    public let grantedQpuSeconds: Double
    public let createdAt: Date
}

extension Project {
    /// Copies projects out of the library.
    static func readAll(_ list: QraceLayer.Projects) throws -> [Project] {
        try (0..<QraceLayer.projectsGetCount(projects: list)).map { index in
            let found = try QraceLayer.projectsGetProject(projects: list, index: index)
            return Project(
                id: found.id ?? "",
                name: found.name ?? "",
                description: found.description ?? "",
                isPersonal: found.isPersonal,
                isActive: found.isActive,
                isPulseAllowed: found.isPulseAllowed,
                qpuSeconds: found.qpuSeconds
            )
        }
    }
}

extension Request {
    /// Copies requests out of the library.
    static func readAll(_ list: QraceLayer.Requests) throws -> [Request] {
        try (0..<QraceLayer.requestsGetCount(requests: list)).map { index in
            let found = try QraceLayer.requestsGetRequest(requests: list, index: index)
            return Request(
                id: found.id ?? "",
                kind: found.kind ?? "",
                projectName: found.projectName ?? "",
                qpuSeconds: found.qpuSeconds,
                reason: found.reason ?? "",
                status: RequestStatus(found.status),
                answer: found.answer ?? "",
                grantedQpuSeconds: found.grantedQpuSeconds,
                createdAt: Date(timeIntervalSince1970: found.createdAt)
            )
        }
    }
}
