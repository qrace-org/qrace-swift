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

let version = "2027.1.6"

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
        takeLibrary("CQrace", checksum: "b04aa60e8f04e518c2745c9e0bd385bbb00c79281b6a5e776f0997b33d0b5cf0"),
        takeLibrary("CQraceControl", checksum: "7742b829f6912d29f4191d2ed692b7c0f03f10ab7262ef84bbdb7da15d50b5d0"),
        takeLibrary("CQraceTuner", checksum: "92b67f9a30e76bd491db1762b5ffc7a9d9a4a5f2c55cd22b968c3d45d78bfdb0"),
        takeLibrary("CQraceTwin", checksum: "d804dc43e9ba84e8014c7c40d8e6225f7928202c6f1f28518cd4fdd1b10d2106"),
        .target(name: "Qrace", dependencies: ["CQrace"], path: "Sources/QraceSDK", linkerSettings: linux + [security]),
        .target(name: "QraceControl", dependencies: ["CQraceControl", "CQraceTwin"], linkerSettings: linux),
        .target(name: "QraceTuner", dependencies: ["CQraceTuner"], linkerSettings: linux),
        .testTarget(name: "PackageTests", dependencies: ["Qrace", "QraceControl", "QraceTuner"]),
    ]
)
