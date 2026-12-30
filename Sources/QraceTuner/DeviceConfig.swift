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

/// The device: its qubits and couplers, and what is known of them before the first node.
public struct DeviceConfig: @unchecked Sendable {
    // Several tasks may use it at once, as the library only reads it.
    let handle: QraceTunerLayer.DeviceConfig

    /// Reads a file by the end of its name: `.json` or `.toml`.
    public init(contentsOfFile path: String) throws {
        let document = try Document(path: path)
        handle = try QraceTunerLayer.deviceConfigRead(text: document.text, format: document.format)
    }

    /// Reads the text of a JSON file.
    public init(json: String) throws {
        handle = try QraceTunerLayer.deviceConfigRead(text: json, format: .json)
    }

    /// Reads the text of a TOML file.
    public init(toml: String) throws {
        handle = try QraceTunerLayer.deviceConfigRead(text: toml, format: .toml)
    }

    /// Gives what was read as the text of JSON.
    public func toJSON() throws -> String {
        try QraceTunerLayer.deviceConfigToJson(config: handle)!
    }
}
