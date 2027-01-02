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

/// A value that a node found.
public struct Fit: Equatable, Sendable {
    public let value: Double
    /// Its standard error, or `nil` if the fit gives none.
    public let error: Double?

    public init(value: Double, error: Double? = nil) {
        self.value = value
        self.error = error
    }
}

/// What a node found of one element, by name.
public typealias Fits = [String: Fit]

/// What a node measured, and what it found in that.
public struct NodeRun: Equatable, Sendable {
    public let node: String
    public let dataset: Dataset
    /// What it found of each qubit or coupler that it calibrated.
    public let fits: [String: Fits]
    /// Why each other one is not calibrated.
    public let failures: [String: TunerError]

    /// Copies a run out of the library.
    init(copying handle: QraceTunerLayer.Run) throws {
        var fits: [String: Fits] = [:]
        var failures: [String: TunerError] = [:]
        for index in 0..<(try QraceTunerLayer.runGetCount(run: handle)) {
            let outcome = try QraceTunerLayer.runGet(run: handle, index: index)
            if outcome.status == .ok {
                fits[outcome.element!] = try copyFits(QraceTunerLayer.runGetFits(run: handle, index: index))
            } else {
                failures[outcome.element!] = TunerError(status: outcome.status, message: outcome.message!)
            }
        }
        node = try QraceTunerLayer.runGetNode(run: handle)!
        dataset = try Dataset(copying: QraceTunerLayer.runGetDataset(run: handle))
        self.fits = fits
        self.failures = failures
    }
}

/// Analyses a recorded dataset, in a folder, for one qubit or coupler, as the node does. It needs no instrument.
public func analyse(_ node: String, folder: String, element: String) async throws -> Fits {
    try await runBlocking {
        let dataset = try QraceTunerLayer.datasetRead(path: folder)
        return try copyFits(QraceTunerLayer.analyse(node: node, dataset: dataset, element: element))
    }
}

private func copyFits(_ handle: QraceTunerLayer.Fits) throws -> Fits {
    var fits: Fits = [:]
    for index in 0..<(try QraceTunerLayer.fitsGetCount(fits: handle)) {
        let fit = try QraceTunerLayer.fitsGet(fits: handle, index: index)
        fits[fit.name!] = Fit(value: fit.value, error: fit.hasError ? fit.error : nil)
    }
    return fits
}
