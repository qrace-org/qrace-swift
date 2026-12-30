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
    /// The version of the library this was generated from.
    static let version = "2027.1.0-rc.5"

    static func check(_ status: Int32) throws {
        if status == 0 {
            return
        }
        throw LibraryFailure.make(
            status: Status.read(status),
            message: readText(qrace_cloud_last_error_message()) ?? "",
            line: 0,
            column: 0,
            detail: nil
        )
    }

    static func takeText(_ text: UnsafeMutablePointer<CChar>?) -> String? {
        defer { qrace_cloud_free_string(text) }
        return readText(text)
    }

    /// Asks for an operation by its name, such as `list_devices`, and gives what the cloud answers.
    ///
    /// `arguments` is a JSON object with the arguments by name, or null for none. `answer` is the text of JSON: `null` if the
    /// cloud only says that it is done. Free it with `qrace_cloud_free_string`.
    static func call(client: Client?, operation: String?, arguments: String?) throws -> String? {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(client) {} }
        let clientNative = client?.pointer
        let operationNative = try arena.copyText(operation)
        let argumentsNative = try arena.copyText(arguments)
        var answerNative: UnsafeMutablePointer<CChar>?
        try check(qrace_cloud_call(clientNative, operationNative, argumentsNative, &answerNative))
        return takeText(answerNative)
    }

    /// Makes ready to ask the cloud at an address, such as `https://cloud.example.com`. Nothing is asked yet.
    ///
    /// The address may be without `https` on this machine only, as anyone on the way could read the token. `token` may be
    /// null: without one, a cloud can be asked little. Free the client with `qrace_cloud_client_free`.
    static func connect(url: String?, token: String?) throws -> Client {
        let arena = Arena()
        defer { arena.free() }
        let urlNative = try arena.copyText(url)
        let tokenNative = try arena.copyText(token)
        var clientNative: OpaquePointer?
        try check(qrace_cloud_connect(urlNative, tokenNative, &clientNative))
        return Client(clientNative)
    }

    /// Makes a token of a user, for whoever runs a cloud and needs no login. The cloud may be running, or not.
    ///
    /// `config` is the text of the cloud's configuration, `email` that of the user, who is created if there is none, and `days`
    /// how long the token lives. The token runs jobs in the project that is the user's alone; if `is_for_everything`, it does
    /// all that the user may instead. Free it with `qrace_cloud_free_string`.
    static func createToken(config: String?, email: String?, isForEverything: Bool, days: UInt32) throws -> String? {
        let arena = Arena()
        defer { arena.free() }
        let configNative = try arena.copyText(config)
        let emailNative = try arena.copyText(email)
        let isForEverythingNative = isForEverything
        let daysNative = days
        var tokenNative: UnsafeMutablePointer<CChar>?
        try check(qrace_cloud_create_token(configNative, emailNative, isForEverythingNative, daysNative, &tokenNative))
        return takeText(tokenNative)
    }

    /// Asks for an operation as `qrace_cloud_call` does, and writes what the cloud gives into a file, such as all that a job
    /// measured, with `get_data`. If it fails, no file is left.
    static func download(client: Client?, operation: String?, arguments: String?, file: String?) throws {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(client) {} }
        let clientNative = client?.pointer
        let operationNative = try arena.copyText(operation)
        let argumentsNative = try arena.copyText(arguments)
        let fileNative = try arena.copyText(file)
        try check(qrace_cloud_download(clientNative, operationNative, argumentsNative, fileNative))
    }

    /// The version of the library. The library owns it: do not free it.
    static func getVersion() -> String? {
        let returnedNative = qrace_cloud_get_version()
        return readText(returnedNative)
    }

    /// Lists the operations that a cloud can be asked for, as a JSON array of objects: the `name` of each, what it `does`, the
    /// names of the arguments that it `takes`, and whether it `gives` `nothing`, a `value` or a `file`. Free it with
    /// `qrace_cloud_free_string`.
    static func listOperations() throws -> String? {
        var operationsNative: UnsafeMutablePointer<CChar>?
        try check(qrace_cloud_list_operations(&operationsNative))
        return takeText(operationsNative)
    }

    /// The address of a cloud, as its configuration has it. The library owns it: do not free it. It is valid until the cloud is
    /// freed.
    static func serverGetUrl(server: Server?) throws -> String? {
        defer { withExtendedLifetime(server) {} }
        let serverNative = server?.pointer
        var urlNative: UnsafePointer<CChar>?
        try check(qrace_cloud_server_get_url(serverNative, &urlNative))
        return readText(urlNative)
    }

    /// Starts a cloud, which is served until `qrace_cloud_server_stop`. Free it with `qrace_cloud_server_free`.
    ///
    /// `config` is the text of a configuration file, in TOML. See docs/configuration.md. It writes no log: run the program
    /// `qrace cloud start` for a cloud that is to stay.
    static func serverStart(config: String?) throws -> Server {
        let arena = Arena()
        defer { arena.free() }
        let configNative = try arena.copyText(config)
        var serverNative: OpaquePointer?
        try check(qrace_cloud_server_start(configNative, &serverNative))
        return Server(serverNative)
    }

    /// Stops a cloud, and returns once it has answered what it has begun, after 10 seconds at most. One that is stopped stays so.
    static func serverStop(server: Server?) throws {
        defer { withExtendedLifetime(server) {} }
        let serverNative = server?.pointer
        try check(qrace_cloud_server_stop(serverNative))
    }

}
