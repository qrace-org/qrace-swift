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

/// The library refused what it was asked. `message` says why.
public struct QraceError: LocalizedError, Equatable, CustomStringConvertible {
    /// What went wrong, as a program may want to tell them apart.
    public enum Kind: Sendable {
        /// A value cannot be used, or a program has a mistake in it.
        case invalidInput
        /// What is asked is not supported.
        case unsupported
        /// A fault of qrace's own.
        case internalError
        /// A server could not be reached, or the connection broke.
        case connectionError
        /// A server did not answer in time.
        case timeout
        /// A server or a quantum computer reported a failure of its own, such as a job that failed.
        case backendError
    }

    public let kind: Kind
    /// What went wrong, in words.
    public let message: String
    /// The line of a program the mistake is at, from 1, or 0 if it is in none.
    public let line: Int
    /// The column of a program the mistake is at, from 1, or 0 if it is in none.
    public let column: Int

    init(_ kind: Kind, _ message: String, line: UInt32 = 0, column: UInt32 = 0) {
        self.kind = kind
        self.message = message
        self.line = Int(line)
        self.column = Int(column)
    }

    public var description: String {
        message
    }

    /// What `localizedDescription` gives.
    public var errorDescription: String? {
        message
    }
}

/// Makes the errors that the generated layer throws. The C ABI of qrace gives no detail.
enum LibraryFailure {
    static func make(
        status: QraceLayer.Status,
        message: String,
        line: UInt32,
        column: UInt32,
        detail _: String?
    ) -> QraceError {
        QraceError(getKind(status), message, line: line, column: column)
    }

    static func makeInvalidArgument(_ message: String) -> QraceError {
        QraceError(.invalidInput, message)
    }

    private static func getKind(_ status: QraceLayer.Status) -> QraceError.Kind {
        switch status {
        case .connectionError: .connectionError
        case .timeout: .timeout
        case .backendError: .backendError
        case .invalidInput: .invalidInput
        case .unsupported: .unsupported
        case .internalError, .ok: .internalError
        }
    }
}
