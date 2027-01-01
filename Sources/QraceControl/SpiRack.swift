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



/// How a DAC goes to a new value: in steps of at most `maxStep`, at `rate` a second, in amperes or volts.
public struct Ramp: Hashable, Sendable {
    public var rate: Double
    public var maxStep: Double

    public init(rate: Double, maxStep: Double) {
        self.rate = rate
        self.maxStep = maxStep
    }
}

/// A Qblox SPI rack: currents on its S4g modules and voltages on its D5a modules.
///
/// Its calls are done one after the other, on a thread of its own. A call that ramps returns when the ramp is
/// done; ``stopRamp()`` stops it.
public actor SpiRack {
    private let queue = InstrumentQueue(label: "qrace.control.spi-rack")
    /// What stops a ramp, which the library lets any thread use.
    private nonisolated(unsafe) var control: QraceControlLayer.RampControl?
    /// None before it is connected, and once it is closed.
    private var openHandle: QraceControlLayer.SpiRack?

    private init() {}

    public nonisolated var unownedExecutor: UnownedSerialExecutor {
        queue.asUnownedSerialExecutor()
    }

    /// Opens the serial port of the rack's controller, such as `/dev/ttyACM0`, or `socket://127.0.0.1:5026` for
    /// an emulated rack. `timeout` is how long the rack has to answer.
    public static func connect(to port: String, timeout: Duration = .seconds(1)) async throws -> SpiRack {
        let rack = SpiRack()
        try await rack.open(port, timeout)
        return rack
    }

    public func getFirmwareVersion() throws -> String {
        try QraceControlLayer.spiRackGetFirmwareVersion(rack: handle)!
    }

    /// The temperature of the controller, in degrees Celsius.
    public func getTemperature() throws -> Double {
        try QraceControlLayer.spiRackGetTemperature(rack: handle)
    }

    /// The positive and the negative battery voltage, in volts.
    public func getBatteryVoltages() throws -> (positive: Double, negative: Double) {
        try QraceControlLayer.spiRackGetBatteryVoltages(rack: handle)
    }

    /// Says what the module at an address, 1 to 15, is.
    public func addSpiModule(_ address: Int, _ moduleType: SpiModuleType) throws {
        try QraceControlLayer.spiRackAddSpiModule(
            rack: handle, address: number(address),
            moduleType: QraceControlLayer.SpiModuleType(rawValue: moduleType.rawValue)!)
    }

    /// Gives the type of each module that was added, by its address.
    public func getModules() throws -> [Int: SpiModuleType] {
        let found = try QraceControlLayer.spiRackGetModules(rack: handle)
        return Dictionary(
            uniqueKeysWithValues: found.modules.map { module in
                (Int(module.address), SpiModuleType(rawValue: module.moduleType.rawValue)!)
            })
    }

    /// Sets the current, in amperes, of a DAC of an S4g.
    public func setCurrent(module: Int, dac: Int, to current: Double) throws {
        try QraceControlLayer.spiRackSetCurrent(rack: handle, module: number(module), dac: number(dac), current: current)
    }

    public func getCurrent(module: Int, dac: Int) throws -> Double {
        try QraceControlLayer.spiRackGetCurrent(rack: handle, module: number(module), dac: number(dac))
    }

    /// Adds the couplers of an SPI configuration, the text of an `spi_config.toml`, to set the current of
    /// each by its name: the S4g that each is on, and the ramp of its DAC.
    public func addCouplers(_ spiConfig: String) throws {
        try QraceControlLayer.spiRackAddCouplers(rack: handle, spiConfig: spiConfig)
    }

    /// Sets the current, in amperes, that biases a coupler, within its `max_current`.
    public func setCouplerCurrent(_ coupler: String, to current: Double) throws {
        try QraceControlLayer.spiRackSetCouplerCurrent(rack: handle, coupler: coupler, current: current)
    }

    public func getCouplerCurrent(_ coupler: String) throws -> Double {
        try QraceControlLayer.spiRackGetCouplerCurrent(rack: handle, coupler: coupler)
    }

    /// Sets the voltage, in volts, of a DAC of a D5a.
    public func setVoltage(module: Int, dac: Int, to voltage: Double) throws {
        try QraceControlLayer.spiRackSetVoltage(rack: handle, module: number(module), dac: number(dac), voltage: voltage)
    }

    public func getVoltage(module: Int, dac: Int) throws -> Double {
        try QraceControlLayer.spiRackGetVoltage(rack: handle, module: number(module), dac: number(dac))
    }

    /// Changes the span of a DAC, keeping what it outputs.
    public func setSpan(module: Int, dac: Int, to span: Span) throws {
        try QraceControlLayer.spiRackSetSpan(
            rack: handle, module: number(module), dac: number(dac),
            span: QraceControlLayer.Span(rawValue: span.rawValue)!)
    }

    public func getSpan(module: Int, dac: Int) throws -> Span {
        let span = try QraceControlLayer.spiRackGetSpan(rack: handle, module: number(module), dac: number(dac))
        return Span(rawValue: span.rawValue)!
    }

    /// The smallest change a DAC makes in its span.
    public func getStepsize(module: Int, dac: Int) throws -> Double {
        try QraceControlLayer.spiRackGetStepsize(rack: handle, module: number(module), dac: number(dac))
    }

    /// Makes a DAC go to each new value by a ramp.
    public func setRamp(module: Int, dac: Int, _ ramp: Ramp) throws {
        try QraceControlLayer.spiRackSetRamp(
            rack: handle, module: number(module), dac: number(dac), rate: ramp.rate, maxStep: ramp.maxStep)
    }

    /// Makes a DAC go to each new value at once.
    public func clearRamp(module: Int, dac: Int) throws {
        try QraceControlLayer.spiRackClearRamp(rack: handle, module: number(module), dac: number(dac))
    }

    /// Gives the ramp of a DAC, or `nil` if it has none.
    public func getRamp(module: Int, dac: Int) throws -> Ramp? {
        let ramp = try QraceControlLayer.spiRackGetRamp(rack: handle, module: number(module), dac: number(dac))
        return ramp.rate == 0 ? nil : Ramp(rate: ramp.rate, maxStep: ramp.maxStep)
    }

    /// Sets every DAC of every module to 0, each by its ramp if it has one.
    public func setDacsZero() throws {
        try QraceControlLayer.spiRackSetDacsZero(rack: handle)
    }

    /// Stops the ramp that is under way, if one is: its DAC stays where it is, and the call that ramps throws an
    /// error of the kind `stopped`.
    public nonisolated func stopRamp() throws {
        try QraceControlLayer.rampControlStop(control: control)
    }

    public nonisolated var isRamping: Bool {
        get throws { try QraceControlLayer.rampControlIsRamping(control: control) }
    }

    /// Closes the connection, once the calls before it are done. What the rack outputs stays.
    public func close() {
        openHandle = nil
    }

    private var handle: QraceControlLayer.SpiRack {
        get throws {
            guard let openHandle else {
                throw ControlError(.connection, "the SPI rack is closed")
            }
            return openHandle
        }
    }

    private func open(_ port: String, _ timeout: Duration) throws {
        openHandle = try QraceControlLayer.spiRackConnect(port: port, timeoutMs: Checks.checkTimeout(timeout))
        control = try QraceControlLayer.spiRackGetRampControl(rack: handle)
    }

    private func number(_ value: Int) throws -> UInt8 {
        guard let checked = UInt8(exactly: value) else {
            throw ControlError(.invalidInput, "\(value) is no module or DAC of an SPI rack")
        }
        return checked
    }
}
