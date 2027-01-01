import AVFoundation
import Observation
import PonumikaCore

/// Optional music during a run: public domain, CC0 and CC BY items from archive.org,
/// streamed only after you turn Music on. The credit stays on screen while it plays.
@MainActor @Observable
final class MusicPlayer {
    static let shared = MusicPlayer()

    private(set) var track: IATrack?
    private(set) var isPlaying = false
    private(set) var message: String?
    private var queue: [IATrack] = []
    private var index = 0
    private var player: AVPlayer?
    private var generation = 0

    /// Spoken guidance and music share the speaker, so music sits lower while Voice guidance is on.
    var volume: Float = 1 { didSet { player?.volume = volume } }

    func start(style: MusicStyle) async {
        generation += 1
        let mine = generation
        message = nil
        do {
            let (data, _) = try await URLSession.shared.data(from: ArchiveMusic.searchURL(style: style))
            let found = try ArchiveMusic.tracks(fromSearch: data).shuffled()
            guard mine == generation else { return }
            queue = found
            index = 0
            guard !queue.isEmpty else { message = "No music found for this mood."; return }
            await playCurrent(mine)
        } catch {
            if mine == generation { message = "Music is unavailable. Check your connection." }
        }
    }

    private func playCurrent(_ mine: Int) async {
        // Some items have no MP3 file; try the next few before giving up.
        for _ in 0..<5 {
            guard mine == generation, index < queue.count else { return }
            let item = queue[index]
            if let (data, _) = try? await URLSession.shared.data(from: ArchiveMusic.metadataURL(id: item.id)),
               let url = ArchiveMusic.mp3URL(fromMetadata: data, id: item.id) {
                guard mine == generation else { return }
                #if os(iOS)
                SoundPlayer.shared.leavesSessionAlone = true
                try? AVAudioSession.sharedInstance().setCategory(.playback)
                try? AVAudioSession.sharedInstance().setActive(true)
                #endif
                let p = AVPlayer(url: url)
                p.volume = volume
                player = p
                track = item
                p.play()
                isPlaying = true
                return
            }
            index += 1
        }
        if mine == generation { message = "Could not play any track. Try again." }
    }

    func toggle() {
        guard let player else { return }
        if isPlaying { player.pause() } else { player.play() }
        isPlaying.toggle()
    }

    func next() async {
        guard !queue.isEmpty else { return }
        player?.pause()
        index = (index + 1) % queue.count
        generation += 1
        await playCurrent(generation)
    }

    func stop() {
        generation += 1
        if player != nil { SoundPlayer.shared.leavesSessionAlone = false }
        player?.pause()
        player = nil
        track = nil
        isPlaying = false
        queue = []
    }
}
