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

let version = "2027.1.9"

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
        takeLibrary("CQrace", checksum: "7aaac9ce18d757d50ab243edc814719188c4d01017525d7943e89a12f0dc9f92"),
        takeLibrary("CQraceControl", checksum: "3fd36c7b0764bf248046b426b4f124f9bf7487308a6923e9afbb370b5c52daba"),
        takeLibrary("CQraceTuner", checksum: "d6e135cb73a042ee744bed75a79fc18b513cd3386b470702d196eb2f6c41e3c7"),
        takeLibrary("CQraceTwin", checksum: "b01f4900a78a86c1bf4600094d134eb060d62bc7516253995d2fd7e15556cabc"),
        .target(name: "Qrace", dependencies: ["CQrace"], path: "Sources/QraceSDK", linkerSettings: linux + [security]),
        .target(name: "QraceControl", dependencies: ["CQraceControl", "CQraceTwin"], linkerSettings: linux),
        .target(name: "QraceTuner", dependencies: ["CQraceTuner"], linkerSettings: linux),
        .testTarget(name: "PackageTests", dependencies: ["Qrace", "QraceControl", "QraceTuner"]),
    ]
)
