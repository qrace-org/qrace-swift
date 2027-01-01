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

let version = "2027.1.4"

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
        takeLibrary("CQrace", checksum: "38531d3519627ba7b93424fc9b655d68c96cc6b709064200ba098f3f40cc3a71"),
        takeLibrary("CQraceControl", checksum: "bf8da678c47af90860bfcc9351791b27a70a882f5d92c29c521bef839befe41a"),
        takeLibrary("CQraceTuner", checksum: "9baf248eb4f03fa41e09e98ebb672c4fd5a0ccb1d233dd0269ca35c5ed5b2307"),
        takeLibrary("CQraceTwin", checksum: "57510e2005e9813f4382518202de396badd1e057f8663f2be6f87dd5e1a7704f"),
        .target(name: "Qrace", dependencies: ["CQrace"], path: "Sources/QraceSDK", linkerSettings: linux + [security]),
        .target(name: "QraceControl", dependencies: ["CQraceControl", "CQraceTwin"], linkerSettings: linux),
        .target(name: "QraceTuner", dependencies: ["CQraceTuner"], linkerSettings: linux),
        .testTarget(name: "PackageTests", dependencies: ["Qrace", "QraceControl", "QraceTuner"]),
    ]
)
