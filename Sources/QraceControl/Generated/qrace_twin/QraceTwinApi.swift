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
//
// Generated from the abi.json of qrace_twin by qrace-control-bindgen. Do not edit.

import CQraceTwin

extension QraceTwinLayer {
    /// The version of the library this was generated from.
    static let version = "2027.1.0-rc.5"

    static func check(_ status: Int32) throws {
        if status == 0 {
            return
        }
        throw TwinLibraryFailure.make(
            status: Status.read(status),
            message: readText(qrace_twin_last_error_message()) ?? "",
            line: 0,
            column: 0,
            detail: nil
        )
    }

    static func takeText(_ text: UnsafeMutablePointer<CChar>?) -> String? {
        defer { qrace_twin_free_string(text) }
        return readText(text)
    }

    /// Writes the values of a chip to `*values`, every one of them set that it has. Its pointers are
    /// valid until the chip is freed.
    static func chipGetValues(chip: Chip?) throws -> ChipValues {
        defer { withExtendedLifetime(chip) {} }
        let chipNative = chip?.pointer
        var valuesNative = CQraceTwin.QraceTwinChipValues()
        try check(qrace_twin_chip_get_values(chipNative, &valuesNative))
        return ChipValues.read(valuesNative)
    }

    /// Makes a chip of values, and checks it as `qrace_twin_chip_read` checks one it reads. A name given
    /// twice is refused. The values are copied: they may be freed once it returns.
    ///
    /// On success `*chip` is a handle to free with `qrace_twin_chip_free`; on failure it is null.
    static func chipNew(values: ChipValues) throws -> Chip {
        let arena = Arena()
        defer { arena.free() }
        let valuesNative = arena.copyOptional(try Optional(values).map { try $0.makeNative(arena) })
        var chipNative: OpaquePointer?
        try check(qrace_twin_chip_new(valuesNative, &chipNative))
        return Chip(chipNative)
    }

    /// Reads a chip from text of a format, and checks it: that it has the attributes of a chip and no
    /// others, each of its type and in its range, and that its names match.
    ///
    /// On success `*chip` is a handle to free with `qrace_twin_chip_free`; on failure it is null.
    static func chipRead(text: String?, format: QraceControlFormat) throws -> Chip {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var chipNative: OpaquePointer?
        try check(qrace_twin_chip_read(textNative, formatNative, &chipNative))
        return Chip(chipNative)
    }

    /// Writes a chip to `*json`, every attribute of it set. Free it with `qrace_twin_free_string`.
    static func chipToJson(chip: Chip?) throws -> String? {
        defer { withExtendedLifetime(chip) {} }
        let chipNative = chip?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_twin_chip_to_json(chipNative, &jsonNative))
        return takeText(jsonNative)
    }

    /// Writes the twin's addresses to `*addresses`. Its pointers are valid until the twin is stopped.
    static func getAddresses(twin: QraceControlTwin?) throws -> Addresses {
        defer { withExtendedLifetime(twin) {} }
        let twinNative = twin?.pointer
        var addressesNative = CQraceTwin.QraceTwinAddresses()
        try check(qrace_twin_get_addresses(twinNative, &addressesNative))
        return Addresses.read(addressesNative)
    }

    /// Writes the version of the library that is loaded to `*version`, as `2027.1.0-rc.5`. It may be
    /// another than the one a program was compiled with. Free it with `qrace_twin_free_string`.
    static func getVersion() throws -> String? {
        var versionNative: UnsafeMutablePointer<CChar>?
        try check(qrace_twin_get_version(&versionNative))
        return takeText(versionNative)
    }

    /// Starts a twin of a chip and the wiring of the instruments to it, on free local ports, and
    /// writes its handle to `*twin`, or null if it fails. The chip and the wiring are copied: they may
    /// be freed once it returns.
    ///
    /// `options` is null for the defaults. A chip and a wiring that do not fit each other, or a module
    /// that does not fit the wiring, are `QRACE_TWIN_INVALID_INPUT`.
    static func start(chip: Chip?, wiring: Wiring?, options: Options?) throws -> QraceControlTwin {
        let arena = Arena()
        defer { arena.free() }
        defer { withExtendedLifetime(chip) {} }
        defer { withExtendedLifetime(wiring) {} }
        let chipNative = chip?.pointer
        let wiringNative = wiring?.pointer
        let optionsNative = arena.copyOptional(try options.map { try $0.makeNative(arena) })
        var twinNative: OpaquePointer?
        try check(qrace_twin_start(chipNative, wiringNative, optionsNative, &twinNative))
        return QraceControlTwin(twinNative)
    }

    /// Writes the values of a wiring to `*values`. Its pointers are valid until the wiring is freed.
    static func wiringGetValues(wiring: Wiring?) throws -> WiringValues {
        defer { withExtendedLifetime(wiring) {} }
        let wiringNative = wiring?.pointer
        var valuesNative = CQraceTwin.QraceTwinWiringValues()
        try check(qrace_twin_wiring_get_values(wiringNative, &valuesNative))
        return WiringValues.read(valuesNative)
    }

    /// Makes a wiring of values, and checks it as `qrace_twin_wiring_read` checks one it reads, as
    /// `qrace_twin_chip_new` makes a chip. Free it with `qrace_twin_wiring_free`.
    static func wiringNew(values: WiringValues) throws -> Wiring {
        let arena = Arena()
        defer { arena.free() }
        let valuesNative = arena.copyOptional(try Optional(values).map { try $0.makeNative(arena) })
        var wiringNative: OpaquePointer?
        try check(qrace_twin_wiring_new(valuesNative, &wiringNative))
        return Wiring(wiringNative)
    }

    /// Reads a wiring from text of a format, as `qrace_twin_chip_read` reads a chip. Its values are
    /// checked as far as they can be without the chip and the cluster, which starting a twin checks.
    /// Free it with `qrace_twin_wiring_free`.
    static func wiringRead(text: String?, format: QraceControlFormat) throws -> Wiring {
        let arena = Arena()
        defer { arena.free() }
        let textNative = try arena.copyText(text)
        let formatNative = format.native
        var wiringNative: OpaquePointer?
        try check(qrace_twin_wiring_read(textNative, formatNative, &wiringNative))
        return Wiring(wiringNative)
    }

    /// Writes a wiring to `*json`. Free it with `qrace_twin_free_string`.
    static func wiringToJson(wiring: Wiring?) throws -> String? {
        defer { withExtendedLifetime(wiring) {} }
        let wiringNative = wiring?.pointer
        var jsonNative: UnsafeMutablePointer<CChar>?
        try check(qrace_twin_wiring_to_json(wiringNative, &jsonNative))
        return takeText(jsonNative)
    }

}
