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
//
// Generated from the abi.json of qrace_cloud by qrace-control-bindgen. Do not edit.

import CQraceCloud

extension QraceCloudLayer {
    /// What a function did: `QRACE_CLOUD_OK`, or why it failed, which `qrace_cloud_last_error_message` says.
    enum Status: Int {
        case ok = 0
        /// What was asked makes no sense.
        case invalidInput = 1
        /// The token is none that the cloud knows, or it has ended.
        case unauthenticated = 2
        /// The user may not do that.
        case forbidden = 3
        /// There is no such thing, or none that the user may see.
        case notFound = 4
        /// It cannot be done as things are now.
        case conflict = 5
        /// Too much was asked in a short time.
        case tooManyRequests = 6
        /// The cloud, a device, or the database of a cloud to be started cannot be used now. It may work later.
        case unavailable = 7
        /// A file cannot be read or written.
        case ioError = 8
        /// A fault in qrace-cloud itself.
        case internalError = 9

        static func read(_ native: Int32) -> Status {
            guard let value = Status(rawValue: Int(native)) else {
                fatalError("the library gave \(native), which is no Status: it is of another version")
            }
            return value
        }
    }

}
