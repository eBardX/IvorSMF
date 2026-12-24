// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorSMF
import Testing

struct SMFSequencerSpecificTests {
}

// MARK: -

extension SMFSequencerSpecificTests {
    @Test
    func bytesValue() {
        let seqSpec = SMFSequencerSpecific(manufacturerID: [0x00, 0x00, 0x41],
                                           data: [0x01, 0x02])

        #expect(seqSpec?.bytesValue == [0x00, 0x00, 0x41, 0x01, 0x02])
    }

    @Test
    func equality() {
        let seqSpec1 = SMFSequencerSpecific(manufacturerID: [0x43],
                                            data: [0x01])
        let seqSpec2 = SMFSequencerSpecific(manufacturerID: [0x43],
                                            data: [0x01])

        #expect(seqSpec1 == seqSpec2)
    }

    @Test
    func hashable() throws {
        let seqSpec1 = try #require(SMFSequencerSpecific(bytesValue: [0x43, 0x01]))
        let seqSpec2 = try #require(SMFSequencerSpecific(bytesValue: [0x43, 0x02]))
        let set: Set<SMFSequencerSpecific> = [seqSpec1, seqSpec1, seqSpec2]

        #expect(set.count == 2)
    }

    @Test
    func inequality_differentData() {
        let seqSpec1 = SMFSequencerSpecific(manufacturerID: [0x43],
                                            data: [0x01])
        let seqSpec2 = SMFSequencerSpecific(manufacturerID: [0x43],
                                            data: [0x02])

        #expect(seqSpec1 != seqSpec2)
    }

    @Test
    func inequality_differentManufacturerID() {
        let seqSpec1 = SMFSequencerSpecific(manufacturerID: [0x41],
                                            data: [0x01])
        let seqSpec2 = SMFSequencerSpecific(manufacturerID: [0x43],
                                            data: [0x01])

        #expect(seqSpec1 != seqSpec2)
    }

    @Test
    func init_bytesValue_empty() {
        #expect(SMFSequencerSpecific(bytesValue: []) == nil)
    }

    @Test
    func init_bytesValue_oneByteID() {
        let seqSpec = SMFSequencerSpecific(bytesValue: [0x43, 0x7b, 0x00])

        #expect(seqSpec?.manufacturerID == [0x43])
        #expect(seqSpec?.data == [0x7b, 0x00])
    }

    @Test
    func init_bytesValue_threeByteID() {
        let seqSpec = SMFSequencerSpecific(bytesValue: [0x00, 0x20, 0x29])

        #expect(seqSpec?.manufacturerID == [0x00, 0x20, 0x29])
        #expect(seqSpec?.data.isEmpty == true)
    }

    @Test
    func init_bytesValue_truncatedThreeByteID() {
        #expect(SMFSequencerSpecific(bytesValue: [0x00, 0x20]) == nil)
    }

    @Test
    func init_invalidManufacturerID() {
        let seqSpec = SMFSequencerSpecific(manufacturerID: [0x80],
                                           data: [0x01])

        #expect(seqSpec == nil)
    }

    @Test
    func init_validValues() {
        let seqSpec = SMFSequencerSpecific(manufacturerID: [0x43],
                                           data: [0x01, 0x02])

        #expect(seqSpec?.manufacturerID == [0x43])
        #expect(seqSpec?.data == [0x01, 0x02])
    }

    @Test
    func isValidManufacturerID() {
        #expect(SMFSequencerSpecific.isValidManufacturerID([0x43]))
        #expect(SMFSequencerSpecific.isValidManufacturerID([0x00, 0x20, 0x29]))
        #expect(!SMFSequencerSpecific.isValidManufacturerID([]))
        #expect(!SMFSequencerSpecific.isValidManufacturerID([0x00]))
        #expect(!SMFSequencerSpecific.isValidManufacturerID([0x43, 0x00]))
        #expect(!SMFSequencerSpecific.isValidManufacturerID([0x80]))
        #expect(!SMFSequencerSpecific.isValidManufacturerID([0x00, 0x80, 0x00]))
    }

    @Test
    func roundTrip() {
        let bytes: [UInt8] = [0x00, 0x00, 0x41, 0x10, 0x20]

        #expect(SMFSequencerSpecific(bytesValue: bytes)?.bytesValue == bytes)
    }
}
