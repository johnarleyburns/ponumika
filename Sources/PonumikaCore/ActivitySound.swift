import Foundation

/// What happened that deserves a sound.
public enum SoundEvent: Sendable, Equatable, CaseIterable {
    case start       // a run begins
    case change      // a new round, pose or tip
    case finish      // the run is done
}

/// One note: pitch, length and how fast it dies away.
public struct Note: Sendable, Equatable {
    public let frequency: Double
    public let seconds: Double
    /// Seconds after the start of the sound.
    public let offset: Double
    public init(frequency: Double, seconds: Double, offset: Double) {
        self.frequency = frequency; self.seconds = seconds; self.offset = offset
    }
}

/// A sound as a few notes. Every activity has its own base pitch, so you can
/// tell them apart without looking (owner's rule: different tones per activity).
public enum ActivitySound {
    /// Pentatonic notes (C major pentatonic over two octaves), one per activity
    /// in the fixed order, so two activities never share a base pitch.
    static let scale: [Double] = [
        261.63, 293.66, 329.63, 392.00, 440.00,
        523.25, 587.33, 659.25, 783.99, 880.00,
        1046.50, 1174.66, 1318.51, 1567.98, 1760.00,
        233.08, 246.94, 277.18, 311.13, 349.23, 369.99
    ]

    /// The base pitch of an activity: its place in the catalog order.
    public static func basePitch(for activityID: String) -> Double {
        guard let i = ActivityCatalog.all.firstIndex(where: { $0.id == activityID }) else { return 440 }
        return scale[i % scale.count]
    }

    public static func notes(for activityID: String, event: SoundEvent) -> [Note] {
        let f = basePitch(for: activityID)
        switch event {
        case .start:
            return [Note(frequency: f, seconds: 0.9, offset: 0)]
        case .change:
            return [Note(frequency: f, seconds: 0.5, offset: 0), Note(frequency: f * 1.5, seconds: 0.7, offset: 0.18)]
        case .finish:
            return [Note(frequency: f, seconds: 0.6, offset: 0), Note(frequency: f * 1.25, seconds: 0.6, offset: 0.25),
                    Note(frequency: f * 1.5, seconds: 1.2, offset: 0.5)]
        }
    }

    /// Meditation and sleep use a single long bell and nothing else; driving is
    /// voice only and plays no tones.
    public static func isSilent(_ activityID: String) -> Bool { activityID == "drive" }
}

/// Renders notes to a 16-bit mono WAV so the app can play them with no audio
/// assets bundled and nothing downloaded.
public enum ToneRenderer {
    public static let sampleRate = 22_050

    public static func wav(_ notes: [Note]) -> Data {
        let total = notes.map { $0.offset + $0.seconds }.max() ?? 0
        let count = Int((total * Double(sampleRate)).rounded(.up))
        var samples = [Double](repeating: 0, count: count)
        for n in notes {
            let start = Int(n.offset * Double(sampleRate))
            let length = Int(n.seconds * Double(sampleRate))
            for i in 0..<length where start + i < count {
                let t = Double(i) / Double(sampleRate)
                let fade = min(1, t / 0.005)                               // 5 ms in: no click
                let decay = exp(-t * 4.5 / n.seconds)                      // bell-like tail
                let tone = sin(2 * .pi * n.frequency * t) + 0.35 * sin(2 * .pi * n.frequency * 2.01 * t)
                samples[start + i] += tone * decay * fade * 0.35
            }
        }
        var pcm = Data()
        for s in samples {
            let v = Int16(max(-1, min(1, s)) * Double(Int16.max))
            pcm.append(contentsOf: [UInt8(truncatingIfNeeded: v), UInt8(truncatingIfNeeded: v >> 8)])
        }
        return header(dataBytes: pcm.count) + pcm
    }

    static func header(dataBytes: Int) -> Data {
        func le32(_ v: Int) -> [UInt8] { (0..<4).map { UInt8(truncatingIfNeeded: v >> ($0 * 8)) } }
        func le16(_ v: Int) -> [UInt8] { (0..<2).map { UInt8(truncatingIfNeeded: v >> ($0 * 8)) } }
        var h = Data("RIFF".utf8)
        h.append(contentsOf: le32(36 + dataBytes))
        h.append(Data("WAVEfmt ".utf8))
        h.append(contentsOf: le32(16))              // fmt chunk size
        h.append(contentsOf: le16(1))               // PCM
        h.append(contentsOf: le16(1))               // mono
        h.append(contentsOf: le32(sampleRate))
        h.append(contentsOf: le32(sampleRate * 2))  // bytes per second
        h.append(contentsOf: le16(2))               // block align
        h.append(contentsOf: le16(16))              // bits per sample
        h.append(Data("data".utf8))
        h.append(contentsOf: le32(dataBytes))
        return h
    }
}
