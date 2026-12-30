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

/// The text of a file, and the format that the end of its name says it is in.
struct Document {
    let text: String
    let format: QraceControlLayer.Format

    /// Reads a file whose name ends in `.json`, `.toml`, `.yaml` or `.yml`.
    init(path: String) throws {
        format = try Document.getFormat(path)
        let text = try String(contentsOfFile: path, encoding: .utf8)
        // Some editors start a file with a byte order mark, which is no part of its text.
        self.text = text.hasPrefix("\u{FEFF}") ? String(text.unicodeScalars.dropFirst()) : text
    }

    private static func getFormat(_ path: String) throws -> QraceControlLayer.Format {
        switch URL(fileURLWithPath: path).pathExtension.lowercased() {
        case "json":
            return .json
        case "toml":
            return .toml
        case "yaml", "yml":
            return .yaml
        default:
            throw ControlError(
                .invalidInput, "the name of \(path) ends in none of .json, .toml, .yaml and .yml")
        }
    }
}
