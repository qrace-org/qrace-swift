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

let version = "2027.1.0-rc.5"

/// Names the C library of a part, which is a file of qrace's release on GitHub.
func takeLibrary(_ name: String, checksum: String) -> Target {
    let release = "https://github.com/qrace-org/qrace/releases/download/v\(version)"
    return .binaryTarget(name: name, url: "\(release)/\(name)-\(version).artifactbundle.zip", checksum: checksum)
}

// What the C libraries take from the system.
let security = LinkerSetting.linkedFramework("Security", .when(platforms: [.macOS]))
let systemConfiguration = LinkerSetting.linkedFramework("SystemConfiguration", .when(platforms: [.macOS]))
let linux = ["dl", "m", "pthread"].map { LinkerSetting.linkedLibrary($0, .when(platforms: [.linux])) }

let package = Package(
    name: "qrace-swift",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "Qrace", targets: ["Qrace"]),
        .library(name: "QraceCloud", targets: ["QraceCloud"]),
        .library(name: "QraceControl", targets: ["QraceControl"]),
        .library(name: "QraceTuner", targets: ["QraceTuner"]),
    ],
    targets: [
        takeLibrary("CQrace", checksum: "88a9e9ca204f71348fbdd6f424782a853ec7d2d136115ced4343e1620abf2a2b"),
        takeLibrary("CQraceCloud", checksum: "055eb9b0ec863996c0167b6c783f1539558f95a2cd77fe41fb5187e447be529d"),
        takeLibrary("CQraceControl", checksum: "8f36469816b3ad36f210090a39557df8dad9f065e91beffa9d6a6307d9aa0583"),
        takeLibrary("CQraceTuner", checksum: "fb875e219718d5b0477838980fb30ba83bd32da800d4b6c05c748303da230a33"),
        takeLibrary("CQraceTwin", checksum: "397169a157a0cfc1a5ea2a07a090f1ba1c3d1d745dbf9bb1578ff18bcc7458df"),
        .target(name: "Qrace", dependencies: ["CQrace"], linkerSettings: linux + [security]),
        .target(
            name: "QraceCloud",
            dependencies: ["CQraceCloud"],
            linkerSettings: linux + [security, systemConfiguration]
        ),
        .target(name: "QraceControl", dependencies: ["CQraceControl", "CQraceTwin"], linkerSettings: linux),
        .target(name: "QraceTuner", dependencies: ["CQraceTuner"], linkerSettings: linux),
    ]
)
