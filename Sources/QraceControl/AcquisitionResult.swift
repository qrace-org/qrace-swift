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


/// What one acquisition measured.
public struct AcquisitionResult: Equatable, Sendable {
    /// What was measured, one repetition after the other. A value nothing was acquired for is NaN.
    public enum Values: Equatable, Sendable {
        /// A 0 or a 1 for each repetition, or the fraction that were 1 if they were averaged.
        case thresholded([Double])
        /// Points of the IQ plane.
        case iq([IQPoint])
        /// Counts of triggers.
        case counts([Double])
        /// Each count of triggers there was, and how many repetitions had it.
        case distribution([TriggerCount])
        /// Times of triggers, in nanoseconds.
        case times([Double])
        /// For each window, the times of its triggers, in nanoseconds.
        case timeTraces([[Double]])
    }

    /// How the acquisition was made.
    public let acquisitionProtocol: AcquisitionProtocol
    /// What repeating the program did to it.
    public let binMode: BinMode
    /// How many repetitions the values hold: 1 if they were averaged into one.
    public let repetitions: Int
    public let values: Values

    public init(
        acquisitionProtocol: AcquisitionProtocol,
        binMode: BinMode,
        repetitions: Int,
        values: Values
    ) {
        self.acquisitionProtocol = acquisitionProtocol
        self.binMode = binMode
        self.repetitions = repetitions
        self.values = values
    }

    /// Copies the results of a run into what the library takes.
    static func writeAll(_ results: [String: AcquisitionResult]) throws -> [QraceControlLayer.AcquisitionResult] {
        try results.sorted { $0.key < $1.key }.map { label, result in try result.write(label) }
    }

    /// Copies one result.
    init(_ result: QraceControlLayer.AcquisitionResult) {
        acquisitionProtocol = AcquisitionProtocol(rawValue: result.protocol_.rawValue)!
        binMode = BinMode(rawValue: result.binMode.rawValue)!
        repetitions = Int(result.repetitions)
        values = AcquisitionResult.readValues(result)
    }

    /// Copies the results of a run out of the library, by label.
    static func readAll(_ results: QraceControlLayer.Results) throws -> [String: AcquisitionResult] {
        var resultsByLabel: [String: AcquisitionResult] = [:]
        for index in 0..<(try QraceControlLayer.resultsGetCount(results: results)) {
            let result = try QraceControlLayer.resultsGet(results: results, index: index)
            resultsByLabel[result.label!] = AcquisitionResult(result)
        }
        return resultsByLabel
    }

    private static func readValues(_ result: QraceControlLayer.AcquisitionResult) -> Values {
        switch result.kind {
        case .thresholded:
            return .thresholded(result.values)
        case .iq:
            return .iq(zip(result.values, result.imaginary).map { IQPoint(i: $0, q: $1) })
        case .counts:
            return .counts(result.values)
        case .distribution:
            let pairs = zip(result.counts, result.occurrences)
            return .distribution(pairs.map { TriggerCount(count: Int($0), occurrences: Int($1)) })
        case .times:
            return .times(result.values)
        case .timeTraces:
            return .timeTraces(readTraces(result))
        }
    }

    private func write(_ label: String) throws -> QraceControlLayer.AcquisitionResult {
        var written = QraceControlLayer.AcquisitionResult(
            label: label,
            protocol_: QraceControlLayer.AcquisitionProtocol(rawValue: acquisitionProtocol.rawValue)!,
            binMode: QraceControlLayer.BinMode(rawValue: binMode.rawValue)!,
            repetitions: try Checks.checkCount(repetitions, "repetitions"),
            kind: .iq,
            values: [],
            imaginary: [],
            counts: [],
            occurrences: [],
            traceEnds: []
        )
        switch values {
        case .thresholded(let bits):
            written.kind = .thresholded
            written.values = bits
        case .iq(let points):
            written.values = points.map(\.i)
        case .counts(let counts):
            written.kind = .counts
            written.values = counts
        case .distribution(let found):
            written.kind = .distribution
            written.counts = try found.map { try Checks.checkCount($0.count, "a count") }
            written.occurrences = try found.map { try Checks.checkCount($0.occurrences, "occurrences") }
        case .times(let times):
            written.kind = .times
            written.values = times
        case .timeTraces(let windows):
            written.kind = .timeTraces
            written.values = windows.flatMap { $0 }
            var end = 0
            written.traceEnds = windows.map { window in
                end += window.count
                return end
            }
        }
        // The library takes as many imaginary parts as values.
        if case .iq(let points) = values {
            written.imaginary = points.map(\.q)
        } else {
            written.imaginary = Array(repeating: 0, count: written.values.count)
        }
        return written
    }

    /// Cuts the times of all windows, which are one after the other, where each window ends.
    private static func readTraces(_ result: QraceControlLayer.AcquisitionResult) -> [[Double]] {
        var traces: [[Double]] = []
        var start = 0
        for end in result.traceEnds {
            traces.append(Array(result.values[start..<end]))
            start = end
        }
        return traces
    }
}

/// A point of the IQ plane.
public struct IQPoint: Hashable, Sendable {
    public let i: Double
    public let q: Double

    public init(i: Double, q: Double) {
        self.i = i
        self.q = q
    }
}

/// How many repetitions had a count of triggers.
public struct TriggerCount: Hashable, Sendable {
    public let count: Int
    public let occurrences: Int

    public init(count: Int, occurrences: Int) {
        self.count = count
        self.occurrences = occurrences
    }
}
