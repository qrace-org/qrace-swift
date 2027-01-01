// This code is part of qrace.
//
// (C) Copyright Chalmers Next Labs AB 2027
//
// This code is licensed under the Apache License, Version 2.0. You may
// obtain a copy of this license in the LICENSE file in the root directory
// of this source tree or at http://www.apache.org/licenses/LICENSE-2.0.
//
// Any modifications or derivative works of this code must retain this
// copyright notice, and modified files need to carry a notice indicating
// that they have been altered from the originals.

import Foundation
import QraceControl

/// What an example did that failed.
public struct ExampleError: Error {
    /// The status that it ended with.
    public let status: Int32
    /// What it printed until then.
    public let output: String
}

/// The folder Examples.
private let examples = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()

/// Runs an example that `swift test` has built.
///
/// - Parameters:
///   - name: The name of the example.
///   - arguments: What it is given.
///   - folder: The folder of Examples that it is run in.
/// - Returns: What it prints.
/// - Throws: ``ExampleError`` if it fails.
public func run(_ name: String, _ arguments: String..., in folder: String) throws -> String {
    let process = Process()
    let pipe = Pipe()
    process.executableURL = examples.appendingPathComponent(".build/debug/\(name)")
    process.arguments = arguments
    process.currentDirectoryURL = examples.appendingPathComponent(folder)
    process.standardOutput = pipe
    try process.run()
    let output = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    process.waitUntilExit()
    guard process.terminationStatus == 0 else {
        throw ExampleError(status: process.terminationStatus, output: output)
    }
    return output
}

/// Reads a file of Examples.
public func read(_ name: String) throws -> String {
    try String(contentsOf: examples.appendingPathComponent(name), encoding: .utf8)
}

/// Starts a twin of the chip in data/twin, which has a cluster, and the SPI rack "spi" with an S4g as module 4.
public func startTwin() throws -> Twin {
    try Twin(chip: Chip(toml: read("data/twin/chip.toml")), wiring: Wiring(toml: read("data/twin/wiring.toml")))
}
