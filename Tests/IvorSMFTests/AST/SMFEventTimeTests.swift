// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorSMF
import IvorSMPTE
import Testing
import XestiTools

struct SMFEventTimeTests {
}

// MARK: -

extension SMFEventTimeTests {
    @Test
    func beatTime() {
        let eventTime = SMFEventTime(uintValue: 960)!                   // swiftlint:disable:this force_unwrapping
        let tickRate = SMFTickRate(uintValue: 480)!                     // swiftlint:disable:this force_unwrapping

        #expect(eventTime.beatTime(tickRate) == 2.0)
    }

    @Test
    func codable() throws {
        let original: SMFEventTime = 480
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(SMFEventTime.self,
                                               from: data)

        #expect(decoded == original)
    }

    @Test
    func codable_decodeFromRawValue() throws {
        let data = Data("480".utf8)
        let decoded = try JSONDecoder().decode(SMFEventTime.self,
                                               from: data)

        #expect(decoded.uintValue == 480)
    }

    @Test
    func codable_decodeInvalidValueThrows() {
        let data = Data("2147483648".utf8)

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(SMFEventTime.self,
                                     from: data)
        }
    }

    @Test
    func comparable() {
        let low: SMFEventTime = 96
        let low2: SMFEventTime = 96
        let high: SMFEventTime = 480

        #expect(low < high)
        #expect(!(high < low))
        #expect(!(low < low2))
    }

    @Test
    func description() {
        let value: SMFEventTime = 480

        #expect(value.description == "480")
    }

    @Test
    func equality() {
        let value1 = SMFEventTime(uintValue: 480)
        let value2 = SMFEventTime(uintValue: 480)

        #expect(value1 == value2)
    }

    @Test
    func hashable() {
        let set: Set<SMFEventTime> = [96, 96, 480]

        #expect(set.count == 2)
    }

    @Test
    func inequality() {
        #expect(SMFEventTime(uintValue: 96) != SMFEventTime(uintValue: 480))
    }

    @Test
    func init_integerLiteral() {
        let value: SMFEventTime = 480

        #expect(value.uintValue == 480)
    }

    @Test
    func init_uintValue() {
        let eventTime = SMFEventTime(uintValue: 0)

        #expect(eventTime != nil)
        #expect(eventTime?.uintValue == 0)

        let eventTime2 = SMFEventTime(uintValue: 0x7fffffff)

        #expect(eventTime2 != nil)
        #expect(eventTime2?.uintValue == 0x7fffffff)
    }

    @Test
    func init_uintValue_invalid() {
        #expect(SMFEventTime(uintValue: 0x80000000) == nil)
    }

    @Test
    func isValid() {
        #expect(SMFEventTime.isValid(0))
        #expect(SMFEventTime.isValid(0x7fffffff))
        #expect(!SMFEventTime.isValid(0x80000000))
    }

    @Test
    func smpteTime() {
        let eventTime = SMFEventTime(uintValue: 100)!                      // swiftlint:disable:this force_unwrapping
        let timeCode = SMFTimeCode(frameRate: .fps25, ticksPerFrame: 4)!   // swiftlint:disable:this force_unwrapping
        let time = eventTime.smpteTime(timeCode)

        #expect(time.frameRate == .fps25)
        #expect(time.hour == 0)
        #expect(time.minute == 0)
        #expect(time.second == 1)
        #expect(time.frame == 0)
        #expect(time.subframe == 0)
    }

    @Test
    func smpteTime_fps2997Drop() {
        let eventTime = SMFEventTime(uintValue: 1_800 * 4)!                  // swiftlint:disable:this force_unwrapping
        let timeCode = SMFTimeCode(frameRate: .fps2997Drop, ticksPerFrame: 4)!   // swiftlint:disable:this force_unwrapping
        let time = eventTime.smpteTime(timeCode)

        #expect(time.frameRate == .fps2997Drop)
        #expect(time.hour == 0)
        #expect(time.minute == 1)
        #expect(time.second == 0)
        #expect(time.frame == 2)
        #expect(time.subframe == 0)
    }

    @Test
    func smpteTime_wrapsAfter24Hours() {
        let eventTime = SMFEventTime(uintValue: (24 * 86_400) + 25)!       // swiftlint:disable:this force_unwrapping
        let timeCode = SMFTimeCode(frameRate: .fps24, ticksPerFrame: 1)!   // swiftlint:disable:this force_unwrapping
        let time = eventTime.smpteTime(timeCode)

        #expect(time.hour == 0)
        #expect(time.minute == 0)
        #expect(time.second == 1)
        #expect(time.frame == 1)
    }

    @Test
    func zero() {
        #expect(SMFEventTime.zero.uintValue == 0)
    }
}
