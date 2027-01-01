// swift-tools-version: 6.2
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
import PackageDescription

let circuits = Target.Dependency.product(name: "Qrace", package: "qrace-swift")
let control = Target.Dependency.product(name: "QraceControl", package: "qrace-swift")
let tuner = Target.Dependency.product(name: "QraceTuner", package: "qrace-swift")

/// Names an example, and its test. Both are in the folder of its name.
func takeExample(_ name: String, uses products: [Target.Dependency]) -> [Target] {
    let words = name.split(separator: "_").map(\.capitalized)
    let test = words.joined() + "Tests"
    let output = name == "bell" ? ["bell.txt"] : []
    return [
        .executableTarget(
            name: name, dependencies: products, path: name, exclude: output + [test + ".swift"], sources: ["main.swift"]),
        .testTarget(
            name: test, dependencies: ["TestUtils", .target(name: name)], path: name, exclude: output + ["main.swift"],
            sources: [test + ".swift"]),
    ]
}

let examples = [
    takeExample("bell", uses: [circuits]),
    takeExample("run_on_twin", uses: [circuits, control]),
    takeExample("run_schedule", uses: [control]),
    takeExample("run_sequence", uses: [control]),
    takeExample("run_two_qubits", uses: [control]),
    takeExample("set_spi_rack", uses: [control]),
    takeExample("tune_qubit", uses: [control, tuner]),
]

let package = Package(
    name: "examples",
    platforms: [.macOS(.v14)],
    dependencies: [.package(name: "qrace-swift", path: "..")],
    targets: [.target(name: "TestUtils", dependencies: [control], path: "TestUtils")] + examples.joined()
)
