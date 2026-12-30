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

// The library lets several threads ask with one client.
extension QraceCloudLayer.Client: @unchecked Sendable {}

/// A cloud at an address, asked with the token of one user. Several tasks may use one at once.
public final class Cloud: Sendable {
    private let client: QraceCloudLayer.Client

    /// Makes ready to ask a cloud. Nothing is asked yet.
    ///
    /// - Parameters:
    ///   - url: The address, such as `https://cloud.example.com`. It may be without `https` on this machine only, as
    ///     anyone on the way could read the token.
    ///   - token: The token. Without one, a cloud can be asked little.
    public init(url: String, token: String? = nil) throws {
        client = try QraceCloudLayer.connect(url: url, token: token)
    }

    /// Asks for an operation by its name, such as `call("get_device", ["name": "loke"])`.
    ///
    /// - Parameters:
    ///   - operation: One of those that ``listOperations()`` lists.
    ///   - arguments: What the operation takes, as values that JSON has. `NSNull()` is its null.
    /// - Returns: What the cloud answers, as `JSONSerialization` reads it, or `nil` if it only says that it is done.
    /// - Throws: A ``CloudError`` if there is no such operation, or if the cloud does not do it.
    @discardableResult
    public func call(_ operation: String, _ arguments: [String: any Sendable] = [:]) async throws -> sending Any? {
        let text = try writeJSON(arguments)
        let answer = try await runBlocking { [self] in
            try QraceCloudLayer.call(client: client, operation: operation, arguments: text)!
        }
        return try readJSON(answer)
    }

    /// Asks as ``call(_:_:)`` does, and writes what the cloud gives into a file.
    ///
    /// `download("get_data", to: "job.npz", ["id": jobId])` gets all that a job measured. If it fails, no file is left.
    public func download(
        _ operation: String, to file: String, _ arguments: [String: any Sendable] = [:]
    ) async throws {
        let text = try writeJSON(arguments)
        try await runBlocking { [self] in
            try QraceCloudLayer.download(client: client, operation: operation, arguments: text, file: file)
        }
    }
}

/// Something that a cloud can be asked.
public struct Operation: Decodable, Equatable, Sendable {
    /// What an operation gives.
    public enum Answer: String, Decodable, Sendable {
        case nothing
        case value
        /// Something for ``Cloud/download(_:to:_:)``.
        case file
    }

    public let name: String
    /// What it does, in words.
    public let does: String
    /// The names of its arguments.
    public let takes: [String]
    public let gives: Answer
}

/// Lists what a cloud can be asked.
public func listOperations() throws -> [Operation] {
    let text = try QraceCloudLayer.listOperations()!
    return try JSONDecoder().decode([Operation].self, from: Data(text.utf8))
}

/// Writes arguments as the text of a JSON object.
private func writeJSON(_ arguments: [String: any Sendable]) throws -> String {
    // Foundation ends the program at a value that JSON does not have.
    guard JSONSerialization.isValidJSONObject(arguments) else {
        throw CloudError(.invalidInput, "an argument has a value that JSON does not have")
    }
    return String(decoding: try JSONSerialization.data(withJSONObject: arguments), as: UTF8.self)
}

/// Reads the value that a text of JSON has, which is `nil` for null.
private func readJSON(_ text: String) throws -> sending Any? {
    let value = try JSONSerialization.jsonObject(with: Data(text.utf8), options: .fragmentsAllowed)
    return value is NSNull ? nil : value
}
