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


/// The value of an `input` of a program: `true`, `3`, `0.5`, or an `Input` of an array, as
/// `Input([0.1, 0.2])`. A duration is in seconds.
public struct Input: Sendable {
    private enum Values {
        case booleans([Bool])
        case integers([Int64])
        case numbers([Double])
    }

    private let values: Values
    /// None for one value.
    private let dimensions: [Int]

    public init(_ value: Bool) {
        values = .booleans([value])
        dimensions = []
    }

    public init(_ value: Int) {
        values = .integers([Int64(value)])
        dimensions = []
    }

    public init(_ value: Double) {
        values = .numbers([value])
        dimensions = []
    }

    /// An array. One of several dimensions has its values row by row: `[2, 3]` is of two rows.
    public init(_ values: [Bool], dimensions: [Int]? = nil) {
        self.values = .booleans(values)
        self.dimensions = dimensions ?? [values.count]
    }

    /// An array. One of several dimensions has its values row by row: `[2, 3]` is of two rows.
    public init(_ values: [Int], dimensions: [Int]? = nil) {
        self.values = .integers(values.map { Int64($0) })
        self.dimensions = dimensions ?? [values.count]
    }

    /// An array. One of several dimensions has its values row by row: `[2, 3]` is of two rows.
    public init(_ values: [Double], dimensions: [Int]? = nil) {
        self.values = .numbers(values)
        self.dimensions = dimensions ?? [values.count]
    }

    /// Gives the input to the library, under the name the program has for it.
    func add(to options: QraceControlLayer.ConversionOptions, name: String) throws {
        switch values {
        case .booleans(let values):
            try QraceControlLayer.conversionOptionsAddBools(
                options: options, name: name, values: values, dimensions: dimensions)
        case .integers(let values):
            try QraceControlLayer.conversionOptionsAddIntegers(
                options: options, name: name, values: values, dimensions: dimensions)
        case .numbers(let values):
            try QraceControlLayer.conversionOptionsAddFloats(
                options: options, name: name, values: values, dimensions: dimensions)
        }
    }
}

extension Input: ExpressibleByBooleanLiteral, ExpressibleByIntegerLiteral, ExpressibleByFloatLiteral {
    public init(booleanLiteral value: Bool) {
        self.init(value)
    }

    public init(integerLiteral value: Int) {
        self.init(value)
    }

    public init(floatLiteral value: Double) {
        self.init(value)
    }
}
