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

/// The library refused what it was asked, an instrument failed, or a node did not calibrate an element.
public struct TunerError: LocalizedError, Equatable, CustomStringConvertible {
    /// What went wrong, as a program may want to tell them apart.
    public enum Kind: Sendable {
        /// An instrument could not be reached, or the connection broke or is closed.
        case connection
        /// An instrument did not answer in time.
        case timeout
        /// An instrument answered with something its protocol does not allow.
        case protocolViolation
        /// An instrument reported an error of its own.
        case instrument
        /// An instrument, or something asked of it, is not supported.
        case unsupported
        /// A value cannot be used.
        case invalidInput
        /// It was stopped before it was done.
        case stopped
        /// A file could not be read or written.
        case file
        /// An analysis did not find what it looks for.
        case analysisFailed
        /// A fault of qrace-tuner's own.
        case internalError
    }

    public let kind: Kind
    /// What went wrong, in words.
    public let message: String

    init(_ kind: Kind, _ message: String) {
        self.kind = kind
        self.message = message
    }

    /// The error of what the library says of a call that failed, or of an element.
    init(status: QraceTunerLayer.Status, message: String) {
        self.init(TunerError.getKind(status), message)
    }

    public var description: String {
        message
    }

    /// What `localizedDescription` gives.
    public var errorDescription: String? {
        message
    }

    private static func getKind(_ status: QraceTunerLayer.Status) -> Kind {
        switch status {
        case .connectionError: .connection
        case .timeout: .timeout
        case .protocolError: .protocolViolation
        case .instrumentError: .instrument
        case .unsupported: .unsupported
        case .invalidInput: .invalidInput
        case .stopped: .stopped
        case .ioError: .file
        case .analysisFailed: .analysisFailed
        case .internalError, .ok: .internalError
        }
    }
}

/// Makes what the generated layer throws.
enum LibraryFailure {
    static func make(
        status: QraceTunerLayer.Status,
        message: String,
        line: UInt32,
        column: UInt32,
        detail: String?
    ) -> TunerError {
        TunerError(status: status, message: message)
    }

    static func makeInvalidArgument(_ message: String) -> TunerError {
        TunerError(.invalidInput, message)
    }
}
