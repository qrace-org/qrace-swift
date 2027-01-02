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

import PackageDescription

let version = "2027.1.7"

/// Names the C library of a part, which is a file of qrace's release on GitHub.
func takeLibrary(_ name: String, checksum: String) -> Target {
    let release = "https://github.com/qrace-org/qrace/releases/download/v\(version)"
    return .binaryTarget(name: name, url: "\(release)/\(name)-\(version).artifactbundle.zip", checksum: checksum)
}

// What the C libraries take from the system.
let security = LinkerSetting.linkedFramework("Security", .when(platforms: [.macOS]))
let linux = ["dl", "m", "pthread"].map { LinkerSetting.linkedLibrary($0, .when(platforms: [.linux])) }

let package = Package(
    name: "qrace-swift",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "Qrace", targets: ["Qrace"]),
        .library(name: "QraceControl", targets: ["QraceControl"]),
        .library(name: "QraceTuner", targets: ["QraceTuner"]),
    ],
    targets: [
        takeLibrary("CQrace", checksum: "99d4a721fa9938757ec3f171d845eeba09720cb8161bfc1c553a28cfaba844f4"),
        takeLibrary("CQraceControl", checksum: "de493b37b9886082d66ff4a6c33611e573701fa87cfd36baf803887475bf1d03"),
        takeLibrary("CQraceTuner", checksum: "b17925b609cc9fb14f6d1799d54b0d15b4fc1ed89d8bc12a3efe13d2ddd686aa"),
        takeLibrary("CQraceTwin", checksum: "62c86a418b511c9e4d711cc82c9e8dd6b1281317b9aa0dc3f0b9fd9f16403a1d"),
        .target(name: "Qrace", dependencies: ["CQrace"], path: "Sources/QraceSDK", linkerSettings: linux + [security]),
        .target(name: "QraceControl", dependencies: ["CQraceControl", "CQraceTwin"], linkerSettings: linux),
        .target(name: "QraceTuner", dependencies: ["CQraceTuner"], linkerSettings: linux),
        .testTarget(name: "PackageTests", dependencies: ["Qrace", "QraceControl", "QraceTuner"]),
    ]
)
