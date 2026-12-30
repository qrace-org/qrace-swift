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

/// What a sweep steps through.
public struct Axis: Equatable, Sendable {
    public let values: [Double]
    /// What more is known of it, as the text of a JSON object.
    public let attributes: String
}

/// What was measured over the axes it names. Its values are in one array, the last axis varying fastest.
public struct Variable: Equatable, Sendable {
    public let axes: [String]
    /// The length of each axis.
    public let shape: [Int]
    /// The values, or their I if they are points of I and Q.
    public let real: [Double]
    /// The Q of each value, or `nil` if they are not points of I and Q.
    public let imaginary: [Double]?
    /// What more is known of it, as the text of a JSON object.
    public let attributes: String
}

/// What a node measured, by name.
public struct Dataset: Equatable, Sendable {
    public let axes: [String: Axis]
    public let variables: [String: Variable]
    /// What the node was run with, as the text of a JSON object.
    public let attributes: String

    /// Reads the dataset that a session with an output recorded in a folder.
    public init(contentsOfFolder folder: String) async throws {
        self = try await runBlocking {
            try Dataset(copying: QraceTunerLayer.datasetRead(path: folder))
        }
    }

    /// Copies a dataset out of the library.
    init(copying handle: QraceTunerLayer.Dataset) throws {
        let axes = try Dataset.copyAxes(handle)
        self.axes = axes
        variables = try Dataset.copyVariables(handle, axes)
        attributes = try QraceTunerLayer.datasetGetAttributes(dataset: handle)!
    }

    private static func copyAxes(_ handle: QraceTunerLayer.Dataset) throws -> [String: Axis] {
        var axes: [String: Axis] = [:]
        for index in 0..<(try QraceTunerLayer.datasetGetAxisCount(dataset: handle)) {
            let axis = try QraceTunerLayer.datasetGetAxis(dataset: handle, index: index)
            axes[axis.name!] = Axis(values: axis.values, attributes: axis.attributes!)
        }
        return axes
    }

    private static func copyVariables(
        _ handle: QraceTunerLayer.Dataset,
        _ axes: [String: Axis]
    ) throws -> [String: Variable] {
        var variables: [String: Variable] = [:]
        for index in 0..<(try QraceTunerLayer.datasetGetVariableCount(dataset: handle)) {
            let variable = try QraceTunerLayer.datasetGetVariable(dataset: handle, index: index)
            let names = variable.axes.map { $0! }
            variables[variable.name!] = Variable(
                axes: names,
                shape: names.map { axes[$0]!.values.count },
                real: variable.real,
                imaginary: variable.imaginary.isEmpty ? nil : variable.imaginary,
                attributes: variable.attributes!
            )
        }
        return variables
    }
}
