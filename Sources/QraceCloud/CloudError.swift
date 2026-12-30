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

/// A cloud did not do what it was asked.
public struct CloudError: LocalizedError, Equatable, CustomStringConvertible {
    /// What kind of failure it is, as a program may want to tell them apart.
    public enum Kind: Sendable {
        /// What was asked makes no sense.
        case invalidInput
        /// The token is none that the cloud knows, or it has ended.
        case unauthenticated
        /// The user may not do that.
        case forbidden
        /// There is no such thing, or none that the user may see.
        case notFound
        /// It cannot be done as things are now.
        case conflict
        /// Too much was asked in a short time.
        case tooManyRequests
        /// The cloud, a device or a database cannot be used now. It may work later.
        case unavailable
        /// A file could not be read or written.
        case file
        /// A fault of qrace-cloud's own.
        case internalError
    }

    public let kind: Kind
    /// What went wrong, in the words of the cloud if it answered.
    public let message: String

    init(_ kind: Kind, _ message: String) {
        self.kind = kind
        self.message = message
    }

    /// The error of what the library says of a call that failed.
    init(status: QraceCloudLayer.Status, message: String) {
        self.init(CloudError.getKind(status), message)
    }

    public var description: String {
        message
    }

    /// What `localizedDescription` gives.
    public var errorDescription: String? {
        message
    }

    /// The kind that a status of the library stands for.
    private static func getKind(_ status: QraceCloudLayer.Status) -> Kind {
        switch status {
        case .invalidInput: .invalidInput
        case .unauthenticated: .unauthenticated
        case .forbidden: .forbidden
        case .notFound: .notFound
        case .conflict: .conflict
        case .tooManyRequests: .tooManyRequests
        case .unavailable: .unavailable
        case .ioError: .file
        case .internalError, .ok: .internalError
        }
    }
}

/// Makes what the generated layer throws.
enum LibraryFailure {
    /// The error of a call that failed.
    static func make(
        status: QraceCloudLayer.Status,
        message: String,
        line: UInt32,
        column: UInt32,
        detail: String?
    ) -> CloudError {
        CloudError(status: status, message: message)
    }

    /// The error of an argument that cannot cross to the library.
    static func makeInvalidArgument(_ message: String) -> CloudError {
        CloudError(.invalidInput, message)
    }
}
