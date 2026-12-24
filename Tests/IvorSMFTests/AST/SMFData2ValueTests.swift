// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorSMF
import Testing
import XestiTools

struct SMFData2ValueTests {
}

// MARK: -

extension SMFData2ValueTests {
    @Test
    func bytesValue() {
        #expect(SMFData2Value(uintValue: 0)?.bytesValue == [0x00, 0x00])
        #expect(SMFData2Value(uintValue: 256)?.bytesValue == [0x01, 0x00])
        #expect(SMFData2Value(uintValue: 65_535)?.bytesValue == [0xff, 0xff])
    }

    @Test
    func codable() throws {
        let original: SMFData2Value = 256
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(SMFData2Value.self,
                                               from: data)

        #expect(decoded == original)
    }

    @Test
    func codable_decodeFromRawValue() throws {
        let data = Data("256".utf8)
        let decoded = try JSONDecoder().decode(SMFData2Value.self,
                                               from: data)

        #expect(decoded.uintValue == 256)
    }

    @Test
    func codable_decodeInvalidValueThrows() {
        let data = Data("65536".utf8)

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(SMFData2Value.self,
                                     from: data)
        }
    }

    @Test
    func comparable() {
        let low: SMFData2Value = 1
        let low2: SMFData2Value = 1
        let high: SMFData2Value = 256

        #expect(low < high)
        #expect(!(high < low))
        #expect(!(low < low2))
    }

    @Test
    func description() {
        let value: SMFData2Value = 256

        #expect(value.description == "256")
    }

    @Test
    func equality() {
        let value1 = SMFData2Value(uintValue: 256)
        let value2 = SMFData2Value(uintValue: 256)

        #expect(value1 == value2)
    }

    @Test
    func hashable() {
        let set: Set<SMFData2Value> = [1, 1, 256]

        #expect(set.count == 2)
    }

    @Test
    func inequality() {
        #expect(SMFData2Value(uintValue: 1) != SMFData2Value(uintValue: 256))
    }

    @Test
    func init_bytesValue() {
        let value = SMFData2Value(bytesValue: [0x01, 0x00])

        #expect(value != nil)
        #expect(value?.uintValue == 256)
    }

    @Test
    func init_bytesValue_invalidCount() {
        #expect(SMFData2Value(bytesValue: []) == nil)
        #expect(SMFData2Value(bytesValue: [0x00]) == nil)
        #expect(SMFData2Value(bytesValue: [0x00, 0x00, 0x00]) == nil)
    }

    @Test
    func init_integerLiteral() {
        let value: SMFData2Value = 256

        #expect(value.uintValue == 256)
    }

    @Test
    func init_uintValue() {
        #expect(SMFData2Value(uintValue: 0) != nil)
        #expect(SMFData2Value(uintValue: 65_535) != nil)
    }

    @Test
    func init_uintValue_invalid() {
        #expect(SMFData2Value(uintValue: 65_536) == nil)
    }

    @Test
    func isValid() {
        #expect(SMFData2Value.isValid(0))
        #expect(SMFData2Value.isValid(65_535))
        #expect(!SMFData2Value.isValid(65_536))
    }
}
