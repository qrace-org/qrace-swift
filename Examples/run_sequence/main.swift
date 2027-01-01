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



// Runs a sequence file on one sequencer of a cluster and prints what it acquired.
//
//     run_sequence ADDRESS SLOT SEQUENCER SEQUENCE
//
// The sequence is such a file as Examples/data/cluster/sequence.json.

import Foundation
import QraceControl

let arguments = Array(CommandLine.arguments.dropFirst())
guard arguments.count == 4, let slot = Int(arguments[1]), let sequencer = Int(arguments[2]) else {
    print("usage: run_sequence ADDRESS SLOT SEQUENCER SEQUENCE")
    exit(64)
}
let sequence = try Q1Sequence(contentsOfFile: arguments[3])

let cluster = try await Cluster.connect(to: arguments[0])
let identity = try await cluster.getIdentity()
print("Connected to \(identity.manufacturer) \(identity.model) (firmware \(identity.firmwareVersion ?? "unknown"))")
let modules = try await cluster.getModules()
for (number, module) in modules.sorted(by: { $0.key < $1.key }) {
    print("  slot \(number): \(module.model)")
}

try await cluster.uploadSequence(slot: slot, sequencer: sequencer, sequence)
try await cluster.armSequencer(slot: slot, sequencer: sequencer)
try await cluster.startSequencer(slot: slot, sequencer: sequencer)
let status = try await cluster.waitForSequencer(slot: slot, sequencer: sequencer)
let flags = status.infoFlags + status.warnFlags + status.errFlags
print(
    "Sequencer \(sequencer) in slot \(slot): \(status.state) (\(status.status)), "
        + "flags: \(flags.joined(separator: ", "))")

if modules[slot]?.model == "cluster_qrm" {
    let acquisitions = try await cluster.getAcquisitions(slot: slot, sequencer: sequencer)
    for (name, found) in acquisitions.sorted(by: { $0.key < $1.key }) {
        print("\(name): path 0 \(found.bins.path0), path 1 \(found.bins.path1)")
    }
}
