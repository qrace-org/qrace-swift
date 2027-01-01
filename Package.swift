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

let version = "2027.1.3"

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
        takeLibrary("CQrace", checksum: "9dc9afe24352219b6c3232a9bfd67ecc7582b397042d1a9a4b05bfc2bc48786e"),
        takeLibrary("CQraceControl", checksum: "2fdde024761ca902ab17059aebd8a32b5bce50ee3f519b9c8400d616fec5986b"),
        takeLibrary("CQraceTuner", checksum: "29cfac5d16d6d421b47c3b40736caae01c8363f09ea7fab54c9a7316d1764fc6"),
        takeLibrary("CQraceTwin", checksum: "d88a94e5aa44d197a41edd1dd9f338c74d88c09a2967bbdd047d6f9fdb362532"),
        .target(name: "Qrace", dependencies: ["CQrace"], linkerSettings: linux + [security]),
        .target(name: "QraceControl", dependencies: ["CQraceControl", "CQraceTwin"], linkerSettings: linux),
        .target(name: "QraceTuner", dependencies: ["CQraceTuner"], linkerSettings: linux),
    ]
)
