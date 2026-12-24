// © 2026 John Gary Pusey (see LICENSE.md)

extension SMFParser {

    // MARK: Public Nested Types

    /// A diagnostic message produced by ``SMFParser`` describing a recovery it
    /// performed while parsing.
    public enum Diagnostic {

        /// A chunk’s declared length exceeded the available data and was clamped
        /// to the remaining bytes.
        case chunkLengthClamped(declared: UInt, available: UInt)

        /// A track chunk had data after its End-of-Track meta-event; the extra
        /// bytes were skipped.
        case dataAfterEndOfTrackSkipped(byteCount: UInt)

        /// A chunk’s type was not four ASCII characters; the chunk was skipped
        /// like any other unrecognized chunk.
        case invalidChunkTypeSkipped([UInt8])

        /// A recognized fixed-length meta-event declared more data bytes than
        /// its type defines; the surplus bytes were ignored (RP-001 p.7).
        case metaEventLengthClamped(type: UInt8, declared: UInt, expected: UInt)

        /// A fixed-length meta-event declared fewer data bytes than its type
        /// defines; the missing bytes cannot be recovered, so the event was
        /// retained as an ``SMFMetaMessage/unknown(_:_:)`` value.
        case metaEventLengthInvalid(type: UInt8, declared: UInt, expected: UInt)

        /// A stray system real-time byte was skipped in the event stream.
        case strayRealTimeByteSkipped

        /// The number of track chunks found differed from the count declared in
        /// the header.
        case trackCountMismatch(declared: UInt, actual: UInt)

        /// A track chunk ended partway through an event; the incomplete event
        /// was skipped and the track ended there.
        case truncatedEventSkipped

        /// The header declared a format other than 0, 1, or 2; the tracks were
        /// read as format 1 (RP-001 p.5).
        case unknownFormatReadAsFormat1(UInt)

        /// A chunk’s type was neither `MThd` nor `MTrk`, so the chunk was
        /// skipped. RP-001 (p.3) allows such chunks, and says to ignore them.
        case unrecognizedChunkSkipped(SMFChunkType)

        /// A variable-length quantity exceeded the 0x0fffffff maximum defined by
        /// RP-001 (p.2) and was clamped to that maximum.
        case variableLengthQuantityClamped
    }
}

// MARK: -

extension SMFParser.Diagnostic {

    // MARK: Public Instance Properties

    /// A human-readable description of this diagnostic.
    public var message: String {
        switch self {
        case let .chunkLengthClamped(declared, available):
            "Chunk length \(declared) exceeds available data; clamped to \(available)"

        case let .dataAfterEndOfTrackSkipped(byteCount):
            "Track chunk had \(byteCount) byte(s) after End-of-Track; skipped"

        case let .invalidChunkTypeSkipped(bytes):
            "Invalid chunk type \(bytes.hex); chunk skipped"

        case let .metaEventLengthClamped(type, declared, expected):
            "Meta-event 0x\(String(type, radix: 16)) declared \(declared) data byte(s); "
                + "clamped to expected \(expected)"

        case let .metaEventLengthInvalid(type, declared, expected):
            "Meta-event 0x\(String(type, radix: 16)) declared \(declared) data byte(s); "
                + "expected \(expected) — retained as unrecognized"

        case .strayRealTimeByteSkipped:
            "Stray system real-time byte skipped"

        case let .trackCountMismatch(declared, actual):
            "Header declared \(declared) track(s); found \(actual)"

        case .truncatedEventSkipped:
            "Track chunk ended partway through an event; incomplete event skipped"

        case let .unknownFormatReadAsFormat1(format):
            "Unknown format \(format); tracks read as format 1"

        case let .unrecognizedChunkSkipped(chunkType):
            "Unrecognized chunk ‘\(chunkType.stringValue)’ skipped"

        case .variableLengthQuantityClamped:
            "Variable-length quantity exceeds 0x0fffffff; clamped to maximum"
        }
    }
}

// MARK: - Equatable

extension SMFParser.Diagnostic: Equatable {
}

// MARK: - Hashable

extension SMFParser.Diagnostic: Hashable {
}

// MARK: - Sendable

extension SMFParser.Diagnostic: Sendable {
}
