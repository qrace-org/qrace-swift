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

/// How many shots measured each value of the bits. A key has a character a bit, the first bit last: a circuit that
/// flips qubit 0 of two and measures both counts `01`.
public typealias Counts = [String: Int]

/// Counts what the bits of a circuit were at the end of each shot, where a device ran it. The circuit is the one that
/// ran, as ``transpile(_:target:options:)`` gave it. `measured` has what each bit was measured as, by its name,
/// `c[0]`: a 0 or a 1 for every measurement into it, shot by shot, as qrace-control gives it.
public func getCountsOfShots(_ circuit: QuantumCircuit, _ measured: [String: [Double]]) throws -> Counts {
    let bits = try QraceLayer.measuredBitsNew()
    for (name, values) in measured {
        try QraceLayer.measuredBitsSet(measured: bits, name: name, values: values)
    }
    return try readCounts(try QraceLayer.getCountsOfShots(circuit: circuit.handle, measured: bits))
}

/// Gives the mean of an observable over the shots that were counted. The observable is of `I` and `Z` only: a count
/// says nothing of an `X` or a `Y`.
public func getExpectationValueOfCounts(_ counts: Counts, _ observable: SparsePauliOp) throws -> Double {
    try QraceLayer.getExpectationValueOfCounts(counts: try writeCounts(counts), observable: observable.handle)
}

/// Copies counts out of the library.
func readCounts(_ handle: QraceLayer.Counts) throws -> [String: Int] {
    var counts: [String: Int] = [:]
    for index in 0..<(try QraceLayer.countsGetCount(counts: handle)) {
        let entry = try QraceLayer.countsGet(counts: handle, index: index)
        counts[entry.key!] = Int(entry.count)
    }
    return counts
}

/// Copies counts into the library.
func writeCounts(_ counts: Counts) throws -> QraceLayer.Counts {
    let values = try counts.map { UInt64(try Checks.checkCount($0.value, "the count of '\($0.key)'")) }
    return try QraceLayer.countsFromList(keys: Array(counts.keys), values: values)
}
