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


/// The transmons, resonators and couplers of a chip, for a ``Twin``.
public struct Chip: @unchecked Sendable {
    // Several tasks may use it at once, as the library only reads it.
    let handle: QraceTwinLayer.Chip

    /// Reads a file by the end of its name: `.toml`, `.json`, `.yaml` or `.yml`.
    public init(contentsOfFile path: String) throws {
        let document = try Document(path: path)
        // The two C ABIs number the formats alike.
        let format = QraceTwinLayer.QraceControlFormat(rawValue: document.format.rawValue)!
        handle = try QraceTwinLayer.chipRead(text: document.text, format: format)
    }

    /// Reads the text of a TOML file.
    public init(toml: String) throws {
        handle = try QraceTwinLayer.chipRead(text: toml, format: .toml)
    }

    /// Makes a chip of values, its parts by name.
    public init(
        transmons: [String: Transmon],
        resonators: [String: Resonator],
        couplers: [String: Coupler] = [:],
        staticZZ: Bool = true,
        noiseSeed: UInt64? = nil,
        fluxPhaseBins: Int? = nil
    ) throws {
        let values = QraceTwinLayer.ChipValues(
            transmons: transmons.sorted { $0.key < $1.key }.map { name, transmon in
                QraceTwinLayer.Transmon(
                    name: name,
                    frequency: transmon.frequency,
                    anharmonicity: transmon.anharmonicity,
                    rabiFrequency: transmon.rabiFrequency,
                    t1: transmon.t1,
                    t2: transmon.t2,
                    phaseDirection: QraceTwinLayer.PhaseDirection(rawValue: transmon.phaseDirection.rawValue)!,
                    residualPopulation: transmon.residualPopulation,
                    frequencyDrift: transmon.frequencyDrift
                )
            },
            resonators: resonators.sorted { $0.key < $1.key }.map { name, resonator in
                QraceTwinLayer.Resonator(
                    name: name,
                    frequency: resonator.frequency,
                    dispersiveShift: resonator.dispersiveShift,
                    bareFrequency: resonator.bareFrequency,
                    criticalAmplitude: resonator.criticalAmplitude,
                    internalQuality: resonator.internalQuality,
                    couplingQuality: resonator.couplingQuality
                )
            },
            couplers: couplers.sorted { $0.key < $1.key }.map { name, coupler in
                QraceTwinLayer.Coupler(
                    name: name,
                    transmons: coupler.transmons,
                    maxFrequency: coupler.maxFrequency,
                    asymmetry: coupler.asymmetry,
                    anharmonicity: coupler.anharmonicity,
                    couplings: coupler.couplings,
                    directCoupling: coupler.directCoupling,
                    t1: coupler.t1,
                    t2: coupler.t2,
                    fluxOffset: coupler.fluxOffset,
                    fluxPerCurrent: coupler.fluxPerCurrent,
                    fluxPerAmplitude: coupler.fluxPerAmplitude
                )
            },
            staticZz: staticZZ,
            noiseSeed: noiseSeed,
            fluxPhaseBins: try fluxPhaseBins.map { try Checks.checkCount($0, "fluxPhaseBins") }
        )
        handle = try QraceTwinLayer.chipNew(values: values)
    }

    /// Gives what was read as the text of JSON.
    public func toJSON() throws -> String {
        try QraceTwinLayer.chipToJson(chip: handle)!
    }
}
