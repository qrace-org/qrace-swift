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



/// What a sequencer says of itself.
public struct SequencerStatus: Hashable, Sendable {
    public let status: SequencerHealth
    public let state: SequencerState
    public let exitCode: Int
    public let infoFlags: [String]
    public let warnFlags: [String]
    public let errFlags: [String]
    public let log: String
}

/// What a sequencer acquired under one name.
public struct Acquisition: Sendable {
    /// The number its program knows it by.
    public let index: Int
    /// The raw input of both paths.
    public let scope: (path0: ScopePath, path1: ScopePath)
    /// A value for each bin. A bin nothing was acquired into is NaN, with an `avgCnt` of 0.
    public let bins: Bins
}

public struct ScopePath: Hashable, Sendable {
    public let data: [Double]
    public let isOutOfRange: Bool
    public let avgCnt: Int
}

public struct Bins: Sendable {
    public let path0: [Double]
    public let path1: [Double]
    public let threshold: [Double]
    public let avgCnt: [Int]
}

/// The outputs of a module that each path of a sequencer is connected to.
public struct ChannelMap: Hashable, Sendable {
    public var path0: [Int]
    public var path1: [Int]

    public init(path0: [Int], path1: [Int]) {
        self.path0 = path0
        self.path1 = path1
    }
}

/// What the sequencers of a cluster do one by one, and the settings of its modules.
extension Cluster {
    /// Throws the errors the cluster has queued, if it has any.
    public func checkErrorQueue() throws {
        try QraceControlLayer.qbloxCheckErrorQueue(cluster: handle)
    }

    /// Replaces the sequence of a sequencer.
    public func uploadSequence(slot: Int, sequencer: Int, _ sequence: Q1Sequence) throws {
        try QraceControlLayer.qbloxUploadSequence(
            cluster: handle, slot: number(slot), sequencer: number(sequencer), sequence: sequence.makeHandle())
    }

    public func armSequencer(slot: Int, sequencer: Int) throws {
        try QraceControlLayer.qbloxArmSequencer(cluster: handle, slot: number(slot), sequencer: number(sequencer))
    }

    public func startSequencer(slot: Int, sequencer: Int) throws {
        try QraceControlLayer.qbloxStartSequencer(cluster: handle, slot: number(slot), sequencer: number(sequencer))
    }

    public func stopSequencer(slot: Int, sequencer: Int) throws {
        try QraceControlLayer.qbloxStopSequencer(cluster: handle, slot: number(slot), sequencer: number(sequencer))
    }

    public func startAllSequencers() throws {
        try QraceControlLayer.qbloxStartAllSequencers(cluster: handle)
    }

    public func stopAllSequencers() throws {
        try QraceControlLayer.qbloxStopAllSequencers(cluster: handle)
    }

    /// Arms the sequencers of instructions the cluster is prepared for.
    public func arm(_ instructions: ClusterInstructions) throws {
        try QraceControlLayer.qbloxArm(cluster: handle, instructions: instructions.handle)
    }

    public func getSequencerStatus(slot: Int, sequencer: Int) throws -> SequencerStatus {
        try read(
            QraceControlLayer.qbloxGetSequencerStatus(
                cluster: handle, slot: number(slot), sequencer: number(sequencer)))
    }

    /// Waits until a sequencer no longer runs, and gives its status.
    public func waitForSequencer(
        slot: Int,
        sequencer: Int,
        timeout: Duration = defaultTimeout
    ) throws -> SequencerStatus {
        try read(
            QraceControlLayer.qbloxWaitForSequencer(
                cluster: handle, slot: number(slot), sequencer: number(sequencer),
                timeoutMs: Checks.checkTimeout(timeout)))
    }

    /// Gives each acquisition a sequencer made, by its name.
    public func getAcquisitions(slot: Int, sequencer: Int) throws -> [String: Acquisition] {
        let found = try QraceControlLayer.qbloxGetAcquisitions(
            cluster: handle, slot: number(slot), sequencer: number(sequencer))
        var acquisitions: [String: Acquisition] = [:]
        for index in 0..<(try QraceControlLayer.acquisitionsGetCount(acquisitions: found)) {
            let item = try QraceControlLayer.acquisitionsGet(acquisitions: found, index: index)
            acquisitions[item.name!] = read(item)
        }
        return acquisitions
    }

    public func deleteAcquisitionData(slot: Int, sequencer: Int) throws {
        try QraceControlLayer.qbloxDeleteAcquisitionData(
            cluster: handle, slot: number(slot), sequencer: number(sequencer))
    }

    /// Moves what the scope recorded into the acquisition `name` of a sequencer.
    public func storeScopeAcquisition(slot: Int, sequencer: Int, name: String) throws {
        try QraceControlLayer.qbloxStoreScopeAcquisition(
            cluster: handle, slot: number(slot), sequencer: number(sequencer), name: name)
    }

    /// Takes the 10 MHz reference from the cluster's own clock, or from its reference input.
    public func setReferenceSource(isInternal: Bool) throws {
        try QraceControlLayer.qbloxSetReferenceSource(cluster: handle, isInternal: isInternal)
    }

    /// Sets a setting of a module that is one number. The `index` says which output, input or oscillator of the
    /// module.
    public func setModuleParameter(slot: Int, _ parameter: ModuleParameter, index: Int, to value: Double) throws {
        try QraceControlLayer.qbloxSetModuleParameter(
            cluster: handle, slot: number(slot),
            parameter: QraceControlLayer.ModuleParameter(rawValue: parameter.rawValue)!, index: number(index),
            value: value)
    }

    public func getModuleParameter(slot: Int, _ parameter: ModuleParameter, index: Int) throws -> Double {
        try QraceControlLayer.qbloxGetModuleParameter(
            cluster: handle, slot: number(slot),
            parameter: QraceControlLayer.ModuleParameter(rawValue: parameter.rawValue)!, index: number(index))
    }

    /// Gives the configuration of a sequencer, as the cluster keeps it.
    public func getSequencerConfig(slot: Int, sequencer: Int) throws -> JSONValue {
        try JSONValue.read(
            QraceControlLayer.qbloxGetSequencerConfig(
                cluster: handle, slot: number(slot), sequencer: number(sequencer))!)
    }

    /// Sets some values of a sequencer's configuration, each by its JSON pointer, as
    /// `["/awg/0/nco/freq_hz": 50e6]`.
    public func updateSequencerConfig(slot: Int, sequencer: Int, changes: [String: JSONValue]) throws {
        try QraceControlLayer.qbloxUpdateSequencerConfig(
            cluster: handle, slot: number(slot), sequencer: number(sequencer),
            changesJson: JSONValue.object(changes).write())
    }

    public func getScopeConfig(slot: Int) throws -> JSONValue {
        try JSONValue.read(QraceControlLayer.qbloxGetScopeConfig(cluster: handle, slot: number(slot))!)
    }

    public func updateScopeConfig(slot: Int, changes: [String: JSONValue]) throws {
        try QraceControlLayer.qbloxUpdateScopeConfig(
            cluster: handle, slot: number(slot), changesJson: JSONValue.object(changes).write())
    }

    public func getIOChannelConfig(slot: Int, channel: Int) throws -> JSONValue {
        try JSONValue.read(
            QraceControlLayer.qbloxGetIoChannelConfig(cluster: handle, slot: number(slot), channel: number(channel))!)
    }

    public func updateIOChannelConfig(slot: Int, channel: Int, changes: [String: JSONValue]) throws {
        try QraceControlLayer.qbloxUpdateIoChannelConfig(
            cluster: handle, slot: number(slot), channel: number(channel),
            changesJson: JSONValue.object(changes).write())
    }

    public func getIOChannelScopeData(slot: Int, channel: Int) throws -> JSONValue {
        try JSONValue.read(
            QraceControlLayer.qbloxGetIoChannelScopeData(
                cluster: handle, slot: number(slot), channel: number(channel))!)
    }

    public func getChannelMap(slot: Int, sequencer: Int) throws -> ChannelMap {
        try read(
            QraceControlLayer.qbloxGetChannelMap(cluster: handle, slot: number(slot), sequencer: number(sequencer)))
    }

    /// Connects the paths of a sequencer to outputs of its module; empty lists disconnect it.
    public func setChannelMap(slot: Int, sequencer: Int, _ map: ChannelMap) throws {
        try QraceControlLayer.qbloxSetChannelMap(
            cluster: handle, slot: number(slot), sequencer: number(sequencer), map: write(map))
    }

    public func getAcquisitionChannelMap(slot: Int, sequencer: Int) throws -> ChannelMap {
        try read(
            QraceControlLayer.qbloxGetAcquisitionChannelMap(
                cluster: handle, slot: number(slot), sequencer: number(sequencer)))
    }

    public func setAcquisitionChannelMap(slot: Int, sequencer: Int, _ map: ChannelMap) throws {
        try QraceControlLayer.qbloxSetAcquisitionChannelMap(
            cluster: handle, slot: number(slot), sequencer: number(sequencer), map: write(map))
    }

    private func number(_ value: Int) throws -> UInt32 {
        try Checks.checkCount(value, "a number of the cluster")
    }

    private func read(_ report: QraceControlLayer.SequencerReport) throws -> SequencerStatus {
        let found = try QraceControlLayer.sequencerReportGet(report: report)
        return SequencerStatus(
            status: SequencerHealth(rawValue: found.status.rawValue)!,
            state: SequencerState(rawValue: found.state.rawValue)!,
            exitCode: Int(found.exitCode),
            infoFlags: found.infoFlags.map { $0! },
            warnFlags: found.warnFlags.map { $0! },
            errFlags: found.errFlags.map { $0! },
            log: found.log!
        )
    }

    private func read(_ item: QraceControlLayer.Acquisition) -> Acquisition {
        Acquisition(
            index: Int(item.index),
            scope: (read(item.scopePath0), read(item.scopePath1)),
            bins: Bins(
                path0: item.integrationPath0,
                path1: item.integrationPath1,
                threshold: item.threshold,
                avgCnt: item.avgCnt.map { Int($0) }
            )
        )
    }

    private func read(_ path: QraceControlLayer.ScopePath) -> ScopePath {
        ScopePath(data: path.data, isOutOfRange: path.isOutOfRange, avgCnt: Int(path.avgCnt))
    }

    private func read(_ channels: QraceControlLayer.Channels) throws -> ChannelMap {
        let map = try QraceControlLayer.channelsGet(channels: channels)
        return ChannelMap(path0: map.path0.map { Int($0) }, path1: map.path1.map { Int($0) })
    }

    private func write(_ map: ChannelMap) throws -> QraceControlLayer.ChannelMap {
        try QraceControlLayer.ChannelMap(path0: map.path0.map(number), path1: map.path1.map(number))
    }
}
