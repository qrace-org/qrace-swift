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


/// The modules of a cluster, and what each output and input is wired to.
public struct HardwareConfig: @unchecked Sendable {
    // Several tasks may use it at once, as the library only reads it.
    let handle: QraceControlLayer.HardwareConfig

    /// Reads a file by the end of its name: `.json`, `.yaml` or `.yml`.
    public init(contentsOfFile path: String) throws {
        let document = try Document(path: path)
        handle = try QraceControlLayer.hardwareConfigRead(text: document.text, format: document.format)
    }

    /// Reads the text of a JSON file.
    public init(json: String) throws {
        handle = try QraceControlLayer.hardwareConfigRead(text: json, format: .json)
    }

    /// Reads the text of a YAML file.
    public init(yaml: String) throws {
        handle = try QraceControlLayer.hardwareConfigRead(text: yaml, format: .yaml)
    }

    /// Gives what was read as the text of JSON.
    public func toJSON() throws -> String {
        try QraceControlLayer.hardwareConfigToJson(config: handle)!
    }
}
