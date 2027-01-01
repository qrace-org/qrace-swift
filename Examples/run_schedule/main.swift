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



// Compiles a schedule for a cluster, runs it and prints what each acquisition measured.
//
//     run_schedule ADDRESS SCHEDULE HARDWARE [DEVICE]
//
// The schedule is a timed schedule. With a device configuration as a last argument it is a schedule of gates. The
// files of Examples/data/cluster are such: schedule.json or gates.json, hardware_config.json and
// device_config.yaml.

import Foundation
import QraceControl

let arguments = Array(CommandLine.arguments.dropFirst())
guard (3...4).contains(arguments.count) else {
    print("usage: run_schedule ADDRESS SCHEDULE HARDWARE [DEVICE]")
    exit(64)
}

let timed: TimedSchedule
if arguments.count == 4 {
    let schedule = try Schedule(contentsOfFile: arguments[1])
    timed = try compileToDevice(schedule, device: DeviceConfig(contentsOfFile: arguments[3]))
} else {
    timed = try TimedSchedule(contentsOfFile: arguments[1])
}
let compiled = try compileTimedSchedule(timed, hardware: HardwareConfig(contentsOfFile: arguments[2]))
guard compiled.clusters.count == 1, let instructions = compiled.clusters.values.first else {
    print("this example runs a schedule that uses exactly one cluster")
    exit(1)
}

let cluster = try await Cluster.connect(to: arguments[0])
for (label, result) in try await cluster.run(instructions).sorted(by: { $0.key < $1.key }) {
    print("\(label): \(result.values)")
}
