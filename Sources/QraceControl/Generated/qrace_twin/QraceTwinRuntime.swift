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

/// The C ABI of qrace_twin with the values of Swift.
enum QraceTwinLayer {
    /// Keeps the copies a call points C to until they are freed.
    final class Arena {
        private var blocks: [UnsafeMutableRawPointer] = []

        /// A copy of the text, or a null pointer for none.
        func copyText(_ text: String?) throws -> UnsafePointer<CChar>? {
            guard let text else {
                return nil
            }
            if text.utf8.contains(0) {
                throw TwinLibraryFailure.makeInvalidArgument("a text has a zero byte in it, which is where C would end it")
            }
            return copyArray(text.utf8.map { CChar(bitPattern: $0) } + [0])
        }

        /// A copy of the values, or a null pointer for none.
        func copyArray<Value>(_ values: [Value]) -> UnsafePointer<Value>? {
            if values.isEmpty {
                return nil
            }
            let copy = UnsafeMutablePointer<Value>.allocate(capacity: values.count)
            copy.initialize(from: values, count: values.count)
            blocks.append(UnsafeMutableRawPointer(copy))
            return UnsafePointer(copy)
        }

        /// A copy of the value, or a null pointer for none.
        func copyOptional<Value>(_ value: Value?) -> UnsafePointer<Value>? {
            guard let value else {
                return nil
            }
            return copyArray([value])
        }

        func free() {
            for block in blocks {
                block.deallocate()
            }
            blocks = []
        }
    }

    static func readText(_ text: UnsafePointer<CChar>?) -> String? {
        guard let text else {
            return nil
        }
        return String(cString: text)
    }

    /// The values C points to. A null pointer is no values, whatever the count.
    static func readArray<Value>(_ values: UnsafePointer<Value>?, _ count: Int) -> [Value] {
        Array(UnsafeBufferPointer(start: values, count: values == nil ? 0 : count))
    }

    /// Copies the values into an array that is in a struct of C, which Swift has as a tuple. If
    /// `isWhole`, there must be as many as the array holds, and at most as many if not.
    static func copyInPlace<Value, Values>(_ values: [Value], to array: inout Values, isWhole: Bool) throws {
        let size = MemoryLayout<Values>.size / MemoryLayout<Value>.stride
        if values.count > size || (isWhole && values.count < size) {
            let taken = isWhole ? "takes \(size)" : "takes at most \(size)"
            throw TwinLibraryFailure.makeInvalidArgument("an array holds \(values.count) values, and \(taken)")
        }
        withUnsafeMutableBytes(of: &array) { bytes in
            let places = bytes.bindMemory(to: Value.self)
            for (index, value) in values.enumerated() {
                places[index] = value
            }
        }
    }

    /// The values of an array that is in a struct of C.
    static func readInPlace<Value, Values>(_ array: Values) -> [Value] {
        withUnsafeBytes(of: array) { bytes in
            Array(bytes.bindMemory(to: Value.self))
        }
    }

    /// The length that arrays share, each of which is that long or empty.
    static func getLength(_ name: String, _ lengths: [Int]) throws -> Int {
        let given = lengths.filter { $0 != 0 }
        guard let shared = given.first else {
            return 0
        }
        if let other = given.first(where: { $0 != shared }) {
            throw TwinLibraryFailure.makeInvalidArgument(
                "the arrays that '\(name)' counts differ in length: \(shared) and \(other)")
        }
        return shared
    }
}
