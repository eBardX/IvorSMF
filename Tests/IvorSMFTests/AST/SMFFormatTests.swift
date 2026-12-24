// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorSMF
import Testing
import XestiTools

struct SMFFormatTests {
}

// MARK: -

extension SMFFormatTests {
    @Test
    func bytesValue() {
        #expect(SMFFormat.format0.bytesValue == [0x00, 0x00])
        #expect(SMFFormat.format1.bytesValue == [0x00, 0x01])
        #expect(SMFFormat.format2.bytesValue == [0x00, 0x02])
    }

    @Test
    func codable() throws {
        let original: SMFFormat = 1
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(SMFFormat.self,
                                               from: data)

        #expect(decoded == original)
    }

    @Test
    func codable_decodeFromRawValue() throws {
        let data = Data("1".utf8)
        let decoded = try JSONDecoder().decode(SMFFormat.self,
                                               from: data)

        #expect(decoded.uintValue == 1)
    }

    @Test
    func codable_decodeInvalidValueThrows() {
        let data = Data("3".utf8)

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(SMFFormat.self,
                                     from: data)
        }
    }

    @Test
    func comparable() {
        let low: SMFFormat = 0
        let low2: SMFFormat = 0
        let high: SMFFormat = 1

        #expect(low < high)
        #expect(!(high < low))
        #expect(!(low < low2))
    }

    @Test
    func description() {
        let value: SMFFormat = 1

        #expect(value.description == "1")
    }

    @Test
    func equality() {
        let value1 = SMFFormat(uintValue: 1)
        let value2 = SMFFormat(uintValue: 1)

        #expect(value1 == value2)
    }

    @Test
    func format0() {
        #expect(SMFFormat.format0.uintValue == 0)
    }

    @Test
    func format1() {
        #expect(SMFFormat.format1.uintValue == 1)
    }

    @Test
    func format2() {
        #expect(SMFFormat.format2.uintValue == 2)
    }

    @Test
    func hashable() {
        let set: Set<SMFFormat> = [0, 0, 1]

        #expect(set.count == 2)
    }

    @Test
    func inequality() {
        #expect(SMFFormat(uintValue: 0) != SMFFormat(uintValue: 1))
    }

    @Test
    func init_bytesValue() {
        let format = SMFFormat(bytesValue: [0x00, 0x01])

        #expect(format != nil)
        #expect(format?.uintValue == 1)
    }

    @Test
    func init_bytesValue_invalidCount() {
        #expect(SMFFormat(bytesValue: []) == nil)
        #expect(SMFFormat(bytesValue: [0x00]) == nil)
        #expect(SMFFormat(bytesValue: [0x00, 0x00, 0x00]) == nil)
    }

    @Test
    func init_bytesValue_invalidValue() {
        #expect(SMFFormat(bytesValue: [0x00, 0x03]) == nil)
    }

    @Test
    func init_integerLiteral() {
        let value: SMFFormat = 1

        #expect(value.uintValue == 1)
    }

    @Test
    func init_uintValue() {
        #expect(SMFFormat(uintValue: 0) != nil)
        #expect(SMFFormat(uintValue: 1) != nil)
        #expect(SMFFormat(uintValue: 2) != nil)
    }

    @Test
    func init_uintValue_invalid() {
        #expect(SMFFormat(uintValue: 3) == nil)
    }

    @Test
    func isValid() {
        #expect(SMFFormat.isValid(0))
        #expect(SMFFormat.isValid(1))
        #expect(SMFFormat.isValid(2))
        #expect(!SMFFormat.isValid(3))
    }
}
