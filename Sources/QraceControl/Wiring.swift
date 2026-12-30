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


/// Which output and input of which instrument drives and reads each part of a chip, for a ``Twin``.
public struct Wiring: @unchecked Sendable {
    // Several tasks may use it at once, as the library only reads it.
    let handle: QraceTwinLayer.Wiring

    /// Reads a file by the end of its name: `.toml`, `.json`, `.yaml` or `.yml`.
    public init(contentsOfFile path: String) throws {
        let document = try Document(path: path)
        // The two C ABIs number the formats alike.
        let format = QraceTwinLayer.QraceControlFormat(rawValue: document.format.rawValue)!
        handle = try QraceTwinLayer.wiringRead(text: document.text, format: format)
    }

    /// Reads the text of a TOML file.
    public init(toml: String) throws {
        handle = try QraceTwinLayer.wiringRead(text: toml, format: .toml)
    }

    /// Makes a wiring of values: `drives` by transmon, `fluxes` and `biases` by coupler.
    public init(
        drives: [String: Connector],
        feedlines: [Feedline],
        fluxes: [String: FluxLine] = [:],
        biases: [String: BiasLine] = [:],
        crosstalk: [Crosstalk] = [],
        synq: [String] = []
    ) throws {
        let values = QraceTwinLayer.WiringValues(
            drives: try drives.sorted { $0.key < $1.key }.map { transmon, connector in
                QraceTwinLayer.Drive(transmon: transmon, connector: try Wiring.write(connector))
            },
            feedlines: try feedlines.map { feedline in
                QraceTwinLayer.Feedline(
                    transmons: feedline.transmons,
                    source: try Wiring.write(feedline.source),
                    sink: try Wiring.write(feedline.sink),
                    noise: feedline.noise,
                    delay: Int64(feedline.delay)
                )
            },
            fluxes: try fluxes.sorted { $0.key < $1.key }.map { coupler, line in
                QraceTwinLayer.FluxLine(
                    coupler: coupler, port: try Wiring.write(line.port), mixerFrequency: line.mixerFrequency)
            },
            biases: try biases.sorted { $0.key < $1.key }.map { coupler, line in
                guard let module = UInt8(exactly: line.module), let dac = UInt8(exactly: line.dac) else {
                    throw ControlError(.invalidInput, "the bias of \(coupler) is on no DAC of an SPI rack")
                }
                return QraceTwinLayer.BiasLine(
                    coupler: coupler, component: line.component, module: module, dac: dac,
                    resistance: line.resistance)
            },
            crosstalk: crosstalk.map {
                QraceTwinLayer.Crosstalk(line: $0.line, transmon: $0.transmon, gain: $0.gain, phase: $0.phase)
            },
            synq: synq
        )
        handle = try QraceTwinLayer.wiringNew(values: values)
    }

    private static func write(_ connector: Connector) throws -> QraceTwinLayer.Connector {
        QraceTwinLayer.Connector(
            component: connector.component,
            slot: try Checks.checkCount(connector.slot, "a slot"),
            index: try Checks.checkCount(connector.index, "an index"),
            gain: connector.gain
        )
    }

    /// Gives what was read as the text of JSON.
    public func toJSON() throws -> String {
        try QraceTwinLayer.wiringToJson(wiring: handle)!
    }
}
