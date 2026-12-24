// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorSMF
import Testing

struct SMFParserDiagnosticTests {
}

// MARK: -

extension SMFParserDiagnosticTests {
    @Test
    func hashable() {
        let set: Set<SMFParser.Diagnostic> = [.strayRealTimeByteSkipped,
                                              .strayRealTimeByteSkipped,
                                              .variableLengthQuantityClamped]

        #expect(set.count == 2)
    }

    @Test
    func inequality_differentCase() {
        #expect(SMFParser.Diagnostic.strayRealTimeByteSkipped != .variableLengthQuantityClamped)
    }

    @Test
    func message_chunkLengthClamped() {
        let diagnostic = SMFParser.Diagnostic.chunkLengthClamped(declared: 1_000, available: 42)

        #expect(diagnostic.message.contains("1000"))
        #expect(diagnostic.message.contains("42"))
    }

    @Test
    func message_dataAfterEndOfTrackSkipped() {
        let diagnostic = SMFParser.Diagnostic.dataAfterEndOfTrackSkipped(byteCount: 17)

        #expect(diagnostic.message.contains("17"))
    }

    @Test
    func message_invalidChunkTypeSkipped() {
        let diagnostic = SMFParser.Diagnostic.invalidChunkTypeSkipped([0x80, 0x54, 0x72, 0x6b])

        #expect(diagnostic.message.contains("80 54 72 6B"))
    }

    @Test
    func message_metaEventLengthClamped() {
        let diagnostic = SMFParser.Diagnostic.metaEventLengthClamped(type: 0x51,
                                                                     declared: 4,
                                                                     expected: 3)

        #expect(diagnostic.message.contains("51"))
        #expect(diagnostic.message.contains("4"))
        #expect(diagnostic.message.contains("3"))
    }

    @Test
    func message_metaEventLengthInvalid() {
        let diagnostic = SMFParser.Diagnostic.metaEventLengthInvalid(type: 0x51,
                                                                     declared: 2,
                                                                     expected: 3)

        #expect(diagnostic.message.contains("51"))
        #expect(diagnostic.message.contains("2"))
        #expect(diagnostic.message.contains("3"))
    }

    @Test
    func message_strayRealTimeByteSkipped() {
        #expect(!SMFParser.Diagnostic.strayRealTimeByteSkipped.message.isEmpty)
    }

    @Test
    func message_trackCountMismatch() {
        let diagnostic = SMFParser.Diagnostic.trackCountMismatch(declared: 5, actual: 3)

        #expect(diagnostic.message.contains("5"))
        #expect(diagnostic.message.contains("3"))
    }

    @Test
    func message_truncatedEventSkipped() {
        #expect(!SMFParser.Diagnostic.truncatedEventSkipped.message.isEmpty)
    }

    @Test
    func message_unknownFormatReadAsFormat1() {
        #expect(SMFParser.Diagnostic.unknownFormatReadAsFormat1(3).message.contains("3"))
    }

    @Test
    func message_unrecognizedChunkSkipped() throws {
        let diagnostic = try SMFParser.Diagnostic.unrecognizedChunkSkipped(#require(SMFChunkType(stringValue: "XFIH")))

        #expect(diagnostic.message.contains("‘XFIH’"))
    }

    @Test
    func message_variableLengthQuantityClamped() {
        #expect(!SMFParser.Diagnostic.variableLengthQuantityClamped.message.isEmpty)
    }
}
