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

/// The page a drawing is made for.
public enum Theme: Int, Sendable {
    /// Dark lines on white.
    case light = 0
    /// Light lines on near black.
    case dark = 1

    var layerTheme: QraceLayer.Theme {
        QraceLayer.Theme(rawValue: rawValue)!
    }
}

extension QuantumCircuit {
    /// Draws the circuit as text, for a terminal. `fold` is the most characters a line has, 80 if left out, or -1 for
    /// lines as long as the circuit.
    public func draw(fold: Int? = nil) throws -> String {
        let options = try QraceLayer.drawOptionsNew()
        if let fold {
            try QraceLayer.drawOptionsSetFold(options: options, fold: try Checks.checkInt32(fold, "fold"))
        }
        return try QraceLayer.draw(circuit: handle, options: options)!
    }

    /// Draws the circuit as the text of an SVG file, for a page. `fold` is the most columns of the circuit a row has,
    /// 25 if left out, or -1 for one row, and `width` the most units a row is wide, before the drawing is scaled. `scale`
    /// is how many times its own size the drawing is shown at.
    public func drawSVG(
        fold: Int? = nil,
        width: Double? = nil,
        scale: Double = 1,
        theme: Theme = .light
    ) throws -> String {
        let options = try QraceLayer.svgOptionsNew()
        if let fold {
            try QraceLayer.svgOptionsSetFold(options: options, fold: try Checks.checkInt32(fold, "fold"))
        }
        if let width {
            try QraceLayer.svgOptionsSetWidth(options: options, width: width)
        }
        try QraceLayer.svgOptionsSetScale(options: options, scale: scale)
        try QraceLayer.svgOptionsSetTheme(options: options, theme: theme.layerTheme)
        return try QraceLayer.drawSvg(circuit: handle, options: options)!
    }

    /// Draws the circuit as the text of a LaTeX file, for a paper. It uses the package quantikz. `fold` is the most
    /// columns of the circuit a row has, 25 if left out, or -1 for one row.
    public func drawLaTeX(fold: Int? = nil) throws -> String {
        let options = try QraceLayer.latexOptionsNew()
        if let fold {
            try QraceLayer.latexOptionsSetFold(options: options, fold: try Checks.checkInt32(fold, "fold"))
        }
        return try QraceLayer.drawLatex(circuit: handle, options: options)!
    }
}

/// What a run counted, and the name the run has in a chart.
public struct NamedCounts: Sendable {
    public var name: String
    public var counts: Counts

    public init(name: String, counts: Counts) {
        self.name = name
        self.counts = counts
    }
}

/// Draws counts as the text of an SVG chart: a bar for each key, as high as its count, or as the part of the shots that
/// had it if it `shouldShowProbabilities`. `scale` is how many times its own size the chart is shown at.
public func drawHistogramSVG(
    _ counts: Counts,
    scale: Double = 1,
    theme: Theme = .light,
    shouldShowProbabilities: Bool = false
) throws -> String {
    let options = try makeHistogramOptions(scale, theme, shouldShowProbabilities)
    return try QraceLayer.drawHistogramSvg(counts: try writeCounts(counts), options: options)!
}

/// Draws the counts of 1 to 4 runs as one such chart, to compare them: each key has a bar of each run.
public func drawHistogramOfRunsSVG(
    _ runs: [NamedCounts],
    scale: Double = 1,
    theme: Theme = .light,
    shouldShowProbabilities: Bool = false
) throws -> String {
    let options = try makeHistogramOptions(scale, theme, shouldShowProbabilities)
    let named = try QraceLayer.histogramRunsNew()
    for run in runs {
        try QraceLayer.histogramRunsAdd(runs: named, name: run.name, counts: try writeCounts(run.counts))
    }
    return try QraceLayer.drawHistogramOfRunsSvg(runs: named, options: options)!
}

private func makeHistogramOptions(
    _ scale: Double,
    _ theme: Theme,
    _ shouldShowProbabilities: Bool
) throws -> QraceLayer.HistogramOptions {
    let options = try QraceLayer.histogramOptionsNew()
    try QraceLayer.histogramOptionsSetScale(options: options, scale: scale)
    try QraceLayer.histogramOptionsSetTheme(options: options, theme: theme.layerTheme)
    try QraceLayer.histogramOptionsSetShouldShowProbabilities(
        options: options, shouldShowProbabilities: shouldShowProbabilities)
    return options
}
