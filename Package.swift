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

let version = "2027.1.5"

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
        takeLibrary("CQrace", checksum: "fa61f1893c79da99cb26011aa56d3015e92c6251067d553aa32519c2a5152d4b"),
        takeLibrary("CQraceControl", checksum: "4e1bcebf38d0e3c228e05db0c72b7e5e11bae9fa3f37e932f44fb0ad867bcc90"),
        takeLibrary("CQraceTuner", checksum: "aa36e5af89fdd0e89728c07bc70bd9a2338519608adde31240099d83daf59b9f"),
        takeLibrary("CQraceTwin", checksum: "7551c50ee729ace89061b2ffb077d846a037994d461216e5d48185402b20c24a"),
        .target(name: "Qrace", dependencies: ["CQrace"], path: "Sources/QraceSDK", linkerSettings: linux + [security]),
        .target(name: "QraceControl", dependencies: ["CQraceControl", "CQraceTwin"], linkerSettings: linux),
        .target(name: "QraceTuner", dependencies: ["CQraceTuner"], linkerSettings: linux),
        .testTarget(name: "PackageTests", dependencies: ["Qrace", "QraceControl", "QraceTuner"]),
    ]
)
