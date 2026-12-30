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

/// How a twin is started.
public struct TwinOptions: Sendable {
    /// The name the wiring gives the cluster: `cluster` if left out.
    public var cluster: String?
    /// The port the cluster listens on: a free one if left out.
    public var port: UInt16?
    /// What its noise starts from: the seed of the chip if left out.
    public var seed: UInt64?
    /// The module in a slot, where the wiring would have another. Any other slot the wiring names has the
    /// module it needs.
    public var modules: [Int: ModuleType]
    /// What the cluster answers `*IDN?`.
    public var idn: String?
    /// The clusters the wiring names besides, by name.
    public var otherClusters: [String: OtherCluster]

    public init(
        cluster: String? = nil,
        port: UInt16? = nil,
        seed: UInt64? = nil,
        modules: [Int: ModuleType] = [:],
        idn: String? = nil,
        otherClusters: [String: OtherCluster] = [:]
    ) {
        self.cluster = cluster
        self.port = port
        self.seed = seed
        self.modules = modules
        self.idn = idn
        self.otherClusters = otherClusters
    }

    func makeLayerOptions() throws -> QraceTwinLayer.Options {
        let others = try otherClusters.sorted { $0.key < $1.key }.map { name, other in
            QraceTwinLayer.Cluster(name: name, port: other.port ?? 0, modules: try write(other.modules))
        }
        return QraceTwinLayer.Options(
            cluster: cluster, port: port ?? 0, seed: seed, modules: try write(modules), idn: idn,
            otherClusters: others)
    }

    private func write(_ modules: [Int: ModuleType]) throws -> [QraceTwinLayer.Module] {
        try modules.map { slot, type in
            QraceTwinLayer.Module(
                slot: try Checks.checkCount(slot, "a slot"),
                moduleType: QraceTwinLayer.ModuleType(rawValue: type.rawValue)!
            )
        }
    }
}

public final class Twin: @unchecked Sendable {
    /// Where the cluster listens, for ``Cluster/connect(to:timeout:)``.
    public let clusterAddress: String
    /// Where each SPI rack listens, by its name.
    public let rackAddresses: [String: String]
    /// Where each further cluster listens, by its name.
    public let otherClusterAddresses: [String: String]
    /// None once it is stopped, which any task may do.
    private var handle: QraceTwinLayer.QraceControlTwin?
    private let lock = NSLock()

    /// Starts a chip behind the instruments that the wiring names.
    public init(chip: Chip, wiring: Wiring, options: TwinOptions = TwinOptions()) throws {
        let layerOptions = try options.makeLayerOptions()
        let handle = try QraceTwinLayer.start(chip: chip.handle, wiring: wiring.handle, options: layerOptions)
        let addresses = try QraceTwinLayer.getAddresses(twin: handle)
        var rackAddresses: [String: String] = [:]
        for rack in addresses.racks {
            rackAddresses[rack.name!] = rack.address!
        }
        self.handle = handle
        self.rackAddresses = rackAddresses
        otherClusterAddresses = Dictionary(
            uniqueKeysWithValues: addresses.otherClusters.map { ($0.name!, $0.address!) })
        clusterAddress = addresses.cluster!
    }

    /// Stops the twin: its instruments take no more connections.
    public func stop() {
        lock.withLock { handle = nil }
    }
}
