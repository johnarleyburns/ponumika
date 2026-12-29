import Foundation
import Testing
@testable import PonumikaCore

@Suite struct ActivitySoundTests {
    @Test func everyActivityHasItsOwnBasePitch() {
        let pitches = ActivityCatalog.all.map { ActivitySound.basePitch(for: $0.id) }
        #expect(Set(pitches).count == ActivityCatalog.all.count)
        #expect(ActivitySound.basePitch(for: "nope") == 440)
    }

    @Test func eventsHaveTheirOwnShape() {
        let start = ActivitySound.notes(for: "yoga", event: .start)
        let change = ActivitySound.notes(for: "yoga", event: .change)
        let finish = ActivitySound.notes(for: "yoga", event: .finish)
        #expect(start.count == 1 && change.count == 2 && finish.count == 3)
        #expect(finish.map(\.frequency) == finish.map(\.frequency).sorted())    // rising
        #expect(zip(finish, finish.dropFirst()).allSatisfy { $0.offset < $1.offset })
    }

    @Test func drivingIsSilent() {
        #expect(ActivitySound.isSilent("drive"))
        #expect(!ActivitySound.isSilent("walk"))
    }

    @Test func wavHasAValidHeaderAndLength() {
        let notes = ActivitySound.notes(for: "walk", event: .finish)
        let data = ToneRenderer.wav(notes)
        #expect(String(decoding: data.prefix(4), as: UTF8.self) == "RIFF")
        #expect(String(decoding: data[8..<16], as: UTF8.self) == "WAVEfmt ")
        #expect(String(decoding: data[36..<40], as: UTF8.self) == "data")
        let dataBytes = Int(data[40]) | Int(data[41]) << 8 | Int(data[42]) << 16 | Int(data[43]) << 24
        #expect(data.count == 44 + dataBytes)
        let riffSize = Int(data[4]) | Int(data[5]) << 8 | Int(data[6]) << 16 | Int(data[7]) << 24
        #expect(riffSize == 36 + dataBytes)
        let seconds = Double(dataBytes / 2) / Double(ToneRenderer.sampleRate)
        #expect(abs(seconds - 1.7) < 0.01)                      // last note starts at 0.5 and lasts 1.2
    }

    @Test func samplesNeverClipAndAreNotSilent() {
        let data = ToneRenderer.wav(ActivitySound.notes(for: "box", event: .change))
        var peak = 0
        var i = 44
        while i + 1 < data.count {
            let v = Int(Int16(bitPattern: UInt16(data[i]) | UInt16(data[i + 1]) << 8))
            peak = max(peak, abs(v))
            i += 2
        }
        #expect(peak > 1_000)
        #expect(peak < Int(Int16.max))
    }

    @Test func renderingIsDeterministicAndActivitiesDiffer() {
        let a = ToneRenderer.wav(ActivitySound.notes(for: "run", event: .start))
        #expect(a == ToneRenderer.wav(ActivitySound.notes(for: "run", event: .start)))
        #expect(a != ToneRenderer.wav(ActivitySound.notes(for: "walk", event: .start)))
    }

    @Test func noNotesMakeAnEmptyButValidFile() {
        let data = ToneRenderer.wav([])
        #expect(data.count == 44)
    }
}
