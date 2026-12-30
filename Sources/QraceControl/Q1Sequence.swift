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



import Foundation

/// The samples a program plays or weighs with, each from -1 to 1, and the `index` the program refers to them by.
/// Left out, the cluster picks one.
public struct Waveform: Hashable, Sendable, Decodable {
    public var data: [Double]
    public var index: Int?

    public init(_ data: [Double], index: Int? = nil) {
        self.data = data
        self.index = index
    }
}

/// An acquisition a program makes into `numBins` bins, and the `index` the program refers to it by.
public struct AcquisitionSpec: Hashable, Sendable, Decodable {
    public var numBins: Int
    public var index: Int?

    public init(_ numBins: Int, index: Int? = nil) {
        self.numBins = numBins
        self.index = index
    }

    private enum CodingKeys: String, CodingKey {
        case numBins = "num_bins"
        case index
    }
}

/// What one sequencer runs: its program in Q1ASM and, by name, its waveforms, weights and acquisitions. It is the
/// `Sequence` of the Python package, under a name Swift does not have already.
public struct Q1Sequence: Hashable, Sendable, Decodable {
    public var program: String
    public var waveforms: [String: Waveform]
    public var weights: [String: Waveform]
    public var acquisitions: [String: AcquisitionSpec]

    public init(
        program: String,
        waveforms: [String: Waveform] = [:],
        weights: [String: Waveform] = [:],
        acquisitions: [String: AcquisitionSpec] = [:]
    ) {
        self.program = program
        self.waveforms = waveforms
        self.weights = weights
        self.acquisitions = acquisitions
    }

    /// Reads a sequence file of `qblox-instruments`.
    public init(contentsOfFile path: String) throws {
        try self.init(json: String(contentsOfFile: path, encoding: .utf8))
    }

    public init(json: String) throws {
        // The library reads it first, as it refuses what `JSONDecoder` would drop or merge without a word.
        _ = try QraceControlLayer.sequenceRead(text: json, format: .json)
        self = try JSONDecoder().decode(Q1Sequence.self, from: Data(json.utf8))
    }

    public init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        program = try fields.decode(String.self, forKey: .program)
        waveforms = try fields.decodeIfPresent([String: Waveform].self, forKey: .waveforms) ?? [:]
        weights = try fields.decodeIfPresent([String: Waveform].self, forKey: .weights) ?? [:]
        acquisitions = try fields.decodeIfPresent([String: AcquisitionSpec].self, forKey: .acquisitions) ?? [:]
    }

    private enum CodingKeys: CodingKey {
        case program, waveforms, weights, acquisitions
    }

    /// Copies the sequence into the library.
    func makeHandle() throws -> QraceControlLayer.Sequence {
        try QraceControlLayer.sequenceNew(
            program: program,
            waveforms: write(waveforms),
            weights: write(weights),
            acquisitions: acquisitions.sorted { $0.key < $1.key }.map { name, spec in
                QraceControlLayer.AcquisitionSpec(
                    name: name,
                    numBins: try Checks.checkCount(spec.numBins, "numBins"),
                    index: try spec.index.map { try Checks.checkCount($0, "an index") }
                )
            }
        )
    }

    private func write(_ waveforms: [String: Waveform]) throws -> [QraceControlLayer.Waveform] {
        try waveforms.sorted { $0.key < $1.key }.map { name, waveform in
            QraceControlLayer.Waveform(
                name: name,
                data: waveform.data,
                index: try waveform.index.map { try Checks.checkCount($0, "an index") }
            )
        }
    }
}
