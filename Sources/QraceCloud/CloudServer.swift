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

// The library lets a cloud be stopped and freed on another thread than started it.
extension QraceCloudLayer.Server: @unchecked Sendable {}

/// A cloud of one's own, served from when it is made until it is stopped, or nothing holds it any more. It is for tests
/// and trials, and writes no log. One that is to stay is run by `qrace cloud start`.
public final class CloudServer: Sendable {
    /// The address of the cloud, as its configuration has it.
    public let url: String

    private let server: QraceCloudLayer.Server

    /// Starts a cloud.
    ///
    /// - Parameter config: The text of a configuration file, in TOML.
    /// - Throws: A ``CloudError`` if the configuration makes no sense, or if the database, the files or the address in
    ///   it cannot be used.
    public init(config: String) async throws {
        (server, url) = try await runBlocking {
            let server = try QraceCloudLayer.serverStart(config: config)
            return (server, try QraceCloudLayer.serverGetUrl(server: server)!)
        }
    }

    /// Stops the cloud, and returns once it has answered what it has begun, after 10 seconds at most. One that is
    /// stopped stays so.
    public func stop() async throws {
        try await runBlocking { [server] in try QraceCloudLayer.serverStop(server: server) }
    }
}

/// Makes a token of a user, for whoever runs a cloud and needs no login.
///
/// - Parameters:
///   - config: The text of the cloud's configuration. The cloud may be running, or not.
///   - email: The email of the user, who is created if there is none.
///   - days: How long the token lives.
///   - isForEverything: Whether it does all that the user may, in place of running jobs in the project that is theirs
///     alone.
/// - Returns: The token, which the cloud does not keep.
/// - Throws: A ``CloudError`` if the user is shut out, or if the token would live too long.
public func createToken(
    config: String, email: String, days: Int = 30, isForEverything: Bool = false
) async throws -> String {
    guard let days = UInt32(exactly: days) else {
        throw CloudError(.invalidInput, "a token cannot live for \(days) days")
    }
    return try await runBlocking {
        try QraceCloudLayer.createToken(config: config, email: email, isForEverything: isForEverything, days: days)!
    }
}
