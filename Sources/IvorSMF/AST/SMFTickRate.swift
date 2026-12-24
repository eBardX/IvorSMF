// © 2025–2026 John Gary Pusey (see LICENSE.md)

public import IvorMIDI
public import XestiTools

/// The number of MIDI ticks per quarter note for metrical time division
/// (1–32,767).
public struct SMFTickRate {

    // MARK: Public Initializers

    /// Creates an `SMFTickRate` instance with the provided tick rate, or
    /// `nil` if the value is not in the valid range.
    ///
    /// - Parameter uintValue:  The tick rate in ticks per quarter note.
    ///                         Must be in the range 1–32,767.
    public init?(uintValue: UInt) {
        guard Self.isValid(uintValue)
        else { return nil }

        self.uintValue = uintValue
    }

    // MARK: Public Instance Properties

    /// The tick rate in ticks per quarter note.
    public let uintValue: UInt
}

// MARK: -

extension SMFTickRate {

    // MARK: Public Type Methods

    /// Returns a Boolean value indicating whether the provided value is a
    /// valid SMF tick rate.
    ///
    /// A tick rate of zero is not valid, because a quarter note would then
    /// contain no ticks.
    ///
    /// - Parameter uintValue:  The value to validate.
    ///
    /// - Returns:  `true` if the value is in the range 1–32,767; otherwise,
    ///             `false`.
    public static func isValid(_ uintValue: UInt) -> Bool {
        (1...32_767).contains(uintValue)
    }
}

// MARK: - MIDIBytesConvertible

extension SMFTickRate: MIDIBytesConvertible {

    // MARK: Public Initializers

    /// Creates an `SMFTickRate` instance from its SMF encoding, or `nil` if the
    /// bytes do not encode a valid tick rate.
    ///
    /// - Parameter bytesValue: Two bytes holding the number of ticks per
    ///                         quarter note, most significant byte first; the
    ///                         high bit of the first byte must be clear.
    public init?(bytesValue: [UInt8]) {
        guard bytesValue.count == 2
        else { return nil }

        self.init(uintValue: (UInt(bytesValue[0]) << 8) | UInt(bytesValue[1]))
    }

    // MARK: Public Instance Properties

    /// The SMF encoding of this tick rate: two bytes holding the number of
    /// ticks per quarter note, most significant byte first. Never `nil`,
    /// because every valid tick rate can be encoded.
    public var bytesValue: [UInt8]? {
        guard let byte0Value = UInt8(exactly: uintValue >> 8),
              let byte1Value = UInt8(exactly: uintValue & 0xff)
        else { return nil }

        return [byte0Value, byte1Value]
    }
}

// MARK: - UIntRepresentable

extension SMFTickRate: UIntRepresentable {
}
