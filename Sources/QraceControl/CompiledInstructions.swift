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


/// A program as instructions, for every cluster it runs on.
public struct CompiledInstructions: Sendable {
    /// The instructions of each cluster, by its name in the hardware configuration.
    public let clusters: [String: ClusterInstructions]
    /// What to set the local oscillators outside the clusters to, by name: `lo0.frequency`, in hertz, or
    /// `lo0.power`.
    public let generic: [String: Double]

    init(_ compiled: QraceControlLayer.CompiledInstructions) throws {
        clusters = try CompiledInstructions.readClusters(compiled)
        generic = try CompiledInstructions.readGeneric(compiled)
    }

    private static func readClusters(
        _ compiled: QraceControlLayer.CompiledInstructions
    ) throws -> [String: ClusterInstructions] {
        var clusters: [String: ClusterInstructions] = [:]
        for index in 0..<(try QraceControlLayer.compiledInstructionsGetNameCount(compiled: compiled)) {
            let name = try QraceControlLayer.compiledInstructionsGetName(compiled: compiled, index: index)!
            let handle = try QraceControlLayer.compiledInstructionsGetCluster(compiled: compiled, name: name)
            clusters[name] = ClusterInstructions(handle)
        }
        return clusters
    }

    private static func readGeneric(_ compiled: QraceControlLayer.CompiledInstructions) throws -> [String: Double] {
        var settings: [String: Double] = [:]
        for index in 0..<(try QraceControlLayer.compiledInstructionsGetGenericCount(compiled: compiled)) {
            let setting = try QraceControlLayer.compiledInstructionsGetGeneric(compiled: compiled, index: index)
            settings[setting.name!] = setting.value
        }
        return settings
    }
}

/// What one cluster does to run a program: its settings, and what each of its sequencers plays.
public struct ClusterInstructions: @unchecked Sendable {
    // Several tasks may use it at once, as the library only reads it.
    let handle: QraceControlLayer.ClusterInstructions

    init(_ handle: QraceControlLayer.ClusterInstructions) {
        self.handle = handle
    }

    /// Reads what ``toJSON()`` gave, as in another process than compiled it.
    public init(json: String) throws {
        self.init(try QraceControlLayer.clusterInstructionsRead(text: json, format: .json))
    }

    /// Gives the instructions as the text of JSON.
    public func toJSON() throws -> String {
        try QraceControlLayer.clusterInstructionsToJson(instructions: handle)!
    }
}
