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



// Sets a current or a voltage on an SPI rack and reads it back.
//
//     set_spi_rack PORT ADDRESS S4g|D5a DAC VALUE
//
// The arguments are the serial port, the address of the module, its type, the DAC and the value: amperes for an
// S4g, volts for a D5a.

import Foundation
import QraceControl

let arguments = Array(CommandLine.arguments.dropFirst())
guard arguments.count == 5, let address = Int(arguments[1]), let dac = Int(arguments[3]),
    let value = Double(arguments[4]), let moduleType = ["S4g": SpiModuleType.s4g, "D5a": .d5a][arguments[2]]
else {
    print("usage: set_spi_rack PORT ADDRESS S4g|D5a DAC VALUE")
    exit(64)
}

let rack = try await SpiRack.connect(to: arguments[0])
print("firmware \(try await rack.getFirmwareVersion()), \(try await rack.getTemperature()) °C")
try await rack.addSpiModule(address, moduleType)
let unit = moduleType == .s4g ? "A" : "V"
let span = try await rack.getSpan(module: address, dac: dac)
print("span \(span), in steps of \(try await rack.getStepsize(module: address, dac: dac)) \(unit)")

func read() async throws -> Double {
    moduleType == .s4g
        ? try await rack.getCurrent(module: address, dac: dac)
        : try await rack.getVoltage(module: address, dac: dac)
}

let before = try await read()
if moduleType == .s4g {
    try await rack.setCurrent(module: address, dac: dac, to: value)
} else {
    try await rack.setVoltage(module: address, dac: dac, to: value)
}
print("dac \(dac) of module \(address): \(before) \(unit) -> \(try await read()) \(unit)")
