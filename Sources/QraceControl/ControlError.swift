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

/// The library refused what it was asked, or an instrument failed.
public struct ControlError: LocalizedError, Equatable, CustomStringConvertible {
    /// What went wrong, as a program may want to tell them apart.
    public enum Kind: Sendable {
        /// An instrument could not be reached, or a twin could not listen.
        case connection
        /// An instrument took longer than it was given.
        case timeout
        /// An instrument answered what it should not have.
        case protocolViolation
        /// An instrument says that something went wrong.
        case instrument
        /// What is asked is not supported.
        case unsupported
        /// A value cannot be used, or a program has a mistake in it.
        case invalidInput
        /// A fault of qrace-control's own.
        case internalError
        /// It was stopped before it was done.
        case stopped
    }

    public let kind: Kind
    /// What went wrong, in words.
    public let message: String
    /// The line of the program the mistake is at, from 1, or 0 if it is at none.
    public let line: Int
    /// The column of the line, from 1, or 0.
    public let column: Int
    /// What a program is refused for, as the text of JSON, if there is more to say than the message.
    public let detail: String?

    init(_ kind: Kind, _ message: String, line: UInt32 = 0, column: UInt32 = 0, detail: String? = nil) {
        self.kind = kind
        self.message = message
        self.line = Int(line)
        self.column = Int(column)
        self.detail = detail
    }

    public var description: String {
        message
    }

    /// What `localizedDescription` gives.
    public var errorDescription: String? {
        message
    }
}

/// Makes the errors that the generated layer of the library throws.
enum LibraryFailure {
    static func make(
        status: QraceControlLayer.Status,
        message: String,
        line: UInt32,
        column: UInt32,
        detail: String?
    ) -> ControlError {
        ControlError(getKind(status), message, line: line, column: column, detail: detail)
    }

    static func makeInvalidArgument(_ message: String) -> ControlError {
        ControlError(.invalidInput, message)
    }

    private static func getKind(_ status: QraceControlLayer.Status) -> ControlError.Kind {
        switch status {
        case .connectionError: .connection
        case .timeout: .timeout
        case .protocolError: .protocolViolation
        case .instrumentError: .instrument
        case .unsupported: .unsupported
        case .invalidInput: .invalidInput
        case .stopped: .stopped
        case .internalError, .ok: .internalError
        }
    }
}

/// Makes the errors that the generated layer of the twin throws.
enum TwinLibraryFailure {
    static func make(
        status: QraceTwinLayer.Status,
        message: String,
        line: UInt32,
        column: UInt32,
        detail: String?
    ) -> ControlError {
        ControlError(getKind(status), message, line: line, column: column, detail: detail)
    }

    static func makeInvalidArgument(_ message: String) -> ControlError {
        ControlError(.invalidInput, message)
    }

    private static func getKind(_ status: QraceTwinLayer.Status) -> ControlError.Kind {
        switch status {
        case .invalidInput: .invalidInput
        case .listenError: .connection
        case .internalError, .ok: .internalError
        }
    }
}
