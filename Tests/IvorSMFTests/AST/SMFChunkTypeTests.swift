// © 2025–2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorSMF
import Testing
import XestiTools

struct SMFChunkTypeTests {
}

// MARK: -

extension SMFChunkTypeTests {
    @Test
    func codable() throws {
        let original: SMFChunkType = "MTrk"
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(SMFChunkType.self,
                                               from: data)

        #expect(decoded == original)
    }

    @Test
    func codable_decodeFromRawValue() throws {
        let data = Data("\"MTrk\"".utf8)
        let decoded = try JSONDecoder().decode(SMFChunkType.self,
                                               from: data)

        #expect(decoded.stringValue == "MTrk")
    }

    @Test
    func codable_decodeInvalidValueThrows() {
        let data = Data("\"MT\"".utf8)

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(SMFChunkType.self,
                                     from: data)
        }
    }

    @Test
    func comparable() {
        let low: SMFChunkType = "MThd"
        let low2: SMFChunkType = "MThd"
        let high: SMFChunkType = "MTrk"

        #expect(low < high)
        #expect(!(high < low))
        #expect(!(low < low2))
    }

    @Test
    func description() {
        let value: SMFChunkType = "MTrk"

        #expect(value.description == "MTrk")
    }

    @Test
    func equality() {
        let value1 = SMFChunkType(stringValue: "MTrk")
        let value2 = SMFChunkType(stringValue: "MTrk")

        #expect(value1 == value2)
    }

    @Test
    func hashable() {
        let set: Set<SMFChunkType> = ["MThd", "MThd", "MTrk"]

        #expect(set.count == 2)
    }

    @Test
    func header() {
        #expect(SMFChunkType.header.stringValue == "MThd")
    }

    @Test
    func inequality() {
        #expect(SMFChunkType(stringValue: "MThd") != SMFChunkType(stringValue: "MTrk"))
    }

    @Test
    func init_stringLiteral() {
        let value: SMFChunkType = "MTrk"

        #expect(value.stringValue == "MTrk")
    }

    @Test
    func init_stringValue() {
        let ct = SMFChunkType(stringValue: "MThd")

        #expect(ct != nil)
        #expect(ct?.stringValue == "MThd")
    }

    @Test
    func init_stringValue_custom() {
        let ct = SMFChunkType(stringValue: "ABCD")

        #expect(ct != nil)
        #expect(ct?.stringValue == "ABCD")
    }

    @Test
    func init_stringValue_invalid_nonASCII() {
        #expect(SMFChunkType(stringValue: "MTh\u{00E9}") == nil)
    }

    @Test
    func init_stringValue_invalid_tooLong() {
        #expect(SMFChunkType(stringValue: "MThdX") == nil)
    }

    @Test
    func init_stringValue_invalid_tooShort() {
        #expect(SMFChunkType(stringValue: "MT") == nil)
    }

    @Test
    func isValid() {
        #expect(SMFChunkType.isValid("MThd"))
        #expect(SMFChunkType.isValid("MTrk"))
        #expect(SMFChunkType.isValid("ABCD"))
        #expect(!SMFChunkType.isValid("AB"))
        #expect(!SMFChunkType.isValid("ABCDE"))
    }

    @Test
    func track() {
        #expect(SMFChunkType.track.stringValue == "MTrk")
    }
}
