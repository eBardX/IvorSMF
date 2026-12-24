// © 2026 John Gary Pusey (see LICENSE.md)

import IvorMIDI
@testable import IvorSMF
import IvorSMPTE
import Testing

struct SMFValidatorCheckerTests {
}

// MARK: -

extension SMFValidatorCheckerTests {
    @Test
    func checkSequence_cleanSequence_noIssues() {
        let t0 = SMFEventTime(uintValue: 0)!                        // swiftlint:disable:this force_unwrapping
        let noteOn = MIDIChannelMessage(statusByte: 0x90,
                                        dataBytes: [0x3c, 0x64])!   // swiftlint:disable:this force_unwrapping
        let track = SMFTrack(events: [.midi(t0, noteOn),
                                      .meta(t0, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence().isEmpty)
    }

    @Test
    func checkSequence_deltaTimeTooLarge() {
        let tBig = SMFEventTime(uintValue: 0x10000000)!             // swiftlint:disable:this force_unwrapping
        let track = SMFTrack(events: [.meta(tBig, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.deltaTimeTooLarge(trackIndex: 0)])
    }

    @Test
    func checkSequence_eventAfterEndOfTrack() {
        let t0 = SMFEventTime(uintValue: 0)!                        // swiftlint:disable:this force_unwrapping
        let noteOn = MIDIChannelMessage(statusByte: 0x90,
                                        dataBytes: [0x3c, 0x64])!   // swiftlint:disable:this force_unwrapping
        let track = SMFTrack(events: [.meta(t0, .endOfTrack),
                                      .midi(t0, noteOn)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.eventAfterEndOfTrack(trackIndex: 0)])
    }

    @Test
    func checkSequence_eventDataTooLarge() {
        // One byte more than a variable-length quantity can count; both events
        // share the same storage.
        let dataBytes = [UInt8](repeating: 0, count: 0x10000000)
        let track = SMFTrack(events: [.meta(.zero, .unknown(0x60, dataBytes)),
                                      .sysEx(.zero, .escape(dataBytes)),
                                      .meta(.zero, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.eventDataTooLarge(trackIndex: 0),
                                            .eventDataTooLarge(trackIndex: 0)])
    }

    @Test
    func checkSequence_invalidMetaEventType() {
        let track = SMFTrack(events: [.meta(.zero, .unknown(0x80, [])),
                                      .meta(.zero, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.invalidMetaEventType(trackIndex: 0)])
    }

    @Test
    func checkSequence_invalidTrackCount_format0() {
        let sequence = makeSequence(tracks: [])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.invalidTrackCount(trackCount: 0,
                                                               format: .format0)])
    }

    @Test
    func checkSequence_invalidTrackCount_nonFormat0() {
        let sequence = makeSequence(format: .format1, tracks: [])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.invalidTrackCount(trackCount: 0,
                                                               format: .format1)])
    }

    @Test
    func checkSequence_missingEndOfTrack() {
        let t0 = SMFEventTime(uintValue: 0)!                        // swiftlint:disable:this force_unwrapping
        let noteOn = MIDIChannelMessage(statusByte: 0x90,
                                        dataBytes: [0x3c, 0x64])!   // swiftlint:disable:this force_unwrapping
        let track = SMFTrack(events: [.midi(t0, noteOn)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.missingEndOfTrack(trackIndex: 0)])
    }

    @Test
    func checkSequence_multiPacketSysEx_noIssues() {
        let t10 = SMFEventTime(uintValue: 10)!                      // swiftlint:disable:this force_unwrapping
        let track = SMFTrack(events: [.sysEx(.zero, .systemExclusive([0x43])),
                                      .sysEx(t10, .continuation([0x12, 0xf7])),
                                      .sysEx(t10, .escape([0xf8])),
                                      .meta(t10, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence().isEmpty)
    }

    @Test
    func checkSequence_multipleIssues_accumulate() {
        let tBig = SMFEventTime(uintValue: 0x10000000)!             // swiftlint:disable:this force_unwrapping
        let tempo = SMFTempo(uintValue: 500_000)!                   // swiftlint:disable:this force_unwrapping
        let track = SMFTrack(events: [.meta(tBig, .tempo(tempo))])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)
        let issues = checker.checkSequence()

        #expect(issues.contains(.missingEndOfTrack(trackIndex: 0)))
        #expect(issues.contains(.deltaTimeTooLarge(trackIndex: 0)))
        #expect(issues.count == 2)
    }

    @Test
    func checkSequence_orphanSysExContinuation() {
        let track = SMFTrack(events: [.sysEx(.zero, .continuation([0x12, 0xf7])),
                                      .meta(.zero, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.orphanSysExContinuation(trackIndex: 0)])
    }

    @Test(arguments: [SMPTEFrameRate.fps24, .fps25, .fps2997Drop, .fps30])
    func checkSequence_smpteOffset_supportedFrameRate_noIssues(frameRate: SMPTEFrameRate) throws {
        let offset = try #require(SMPTETime(frameRate: frameRate,
                                            hour: 1,
                                            minute: 0,
                                            second: 0,
                                            frame: 0,
                                            subframe: 0))
        let track = SMFTrack(events: [.meta(.zero, .smpteOffset(offset)),
                                      .meta(.zero, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence().isEmpty)
    }

    @Test
    func checkSequence_unencodableSMPTEOffset() throws {
        let offset = try #require(SMPTETime(frameRate: .fps2997,
                                            hour: 1,
                                            minute: 0,
                                            second: 0,
                                            frame: 0,
                                            subframe: 0))
        let track = SMFTrack(events: [.meta(.zero, .smpteOffset(offset)),
                                      .meta(.zero, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.unencodableSMPTEOffset(trackIndex: 0)])
    }

    @Test
    func checkSequence_unencodableText() {
        let t0 = SMFEventTime(uintValue: 0)!                        // swiftlint:disable:this force_unwrapping
        let text = SMFText(stringValue: "\u{1F3B5}")!               // swiftlint:disable:this force_unwrapping
        let track = SMFTrack(events: [.meta(t0, .text(text)),
                                      .meta(t0, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.unencodableText(trackIndex: 0)])
    }

    @Test
    func checkSequence_unterminatedSysEx_atEndOfTrack() {
        let track = SMFTrack(events: [.sysEx(.zero, .systemExclusive([0x43])),
                                      .meta(.zero, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.unterminatedSysEx(trackIndex: 0)])
    }

    @Test
    func checkSequence_unterminatedSysEx_beforeMIDIEvent() {
        let noteOn = MIDIChannelMessage(statusByte: 0x90,
                                        dataBytes: [0x3c, 0x64])!   // swiftlint:disable:this force_unwrapping
        let track = SMFTrack(events: [.sysEx(.zero, .systemExclusive([0x43])),
                                      .midi(.zero, noteOn),
                                      .meta(.zero, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.unterminatedSysEx(trackIndex: 0)])
    }

    @Test
    func checkSequence_unterminatedSysEx_beforeNewMessage() {
        let track = SMFTrack(events: [.sysEx(.zero, .systemExclusive([0x43])),
                                      .sysEx(.zero, .systemExclusive([0x44, 0xf7])),
                                      .meta(.zero, .endOfTrack)])
        let sequence = makeSequence(tracks: [track])
        var checker = SMFValidator.Checker(sequence: sequence)

        #expect(checker.checkSequence() == [.unterminatedSysEx(trackIndex: 0)])
    }
}
