import AVFoundation
import MediaPlayer
import Observation
import PonumikaCore

/// Music: your library, or albums chosen for each mood (public domain, CC0, CC BY) from archive.org,
/// streamed only when you choose Music. The credit stays on screen while it plays.
@MainActor @Observable
final class MusicPlayer {
    static let shared = MusicPlayer()

    private(set) var track: Song?
    private(set) var isPlaying = false
    private(set) var message: String?
    @ObservationIgnored private var queue: [Song] = []
    @ObservationIgnored private var index = 0
    @ObservationIgnored private var player: AVPlayer?
    @ObservationIgnored private var ticker: Task<Void, Never>?
    /// Goes up with every new choice, so an older answer from the network is dropped.
    @ObservationIgnored private var generation = 0
    @ObservationIgnored private var failures = 0

    /// Spoken guidance and music share the speaker, so music sits lower while Voice guidance is on.
    var volume: Float = 1 { didSet { player?.volume = volume } }

    /// Songs of a few of the mood's albums, mixed. Others next time.
    func start(style: MusicStyle) async {
        generation += 1
        let mine = generation
        message = nil
        var songs: [Song] = []
        var tried = 0
        for album in MusicPicks.albums(style).shuffled() {
            guard mine == generation else { return }
            if let (data, _) = try? await URLSession.shared.data(from: ArchiveMusic.metadataURL(id: album.id)) {
                songs += ArchiveMusic.songs(fromMetadata: data, of: album).filter(MusicPicks.isFullSong)
            }
            tried += 1
            if (tried >= 3 && songs.count >= 8) || (tried >= 4 && songs.isEmpty) { break }
        }
        guard mine == generation else { return }
        guard !songs.isEmpty else { message = "Music is unavailable. Check your connection."; return }
        queue = songs.shuffled()
        index = 0
        failures = 0
        await playCurrent(mine)
    }

    /// Your library in a new order each time; your favorites only, when you have any.
    func startMine() {
        let stars = MusicShelf.shared.library.list(favoritesOnly: true)
        let songs = stars.isEmpty ? MusicShelf.shared.library.songs : stars
        guard !songs.isEmpty else {
            stop()
            message = "Add songs first: More, Library, Music."
            return
        }
        play(songs.shuffled(), at: 0)
    }

    func play(_ songs: [Song], at start: Int) {
        guard songs.indices.contains(start) else { return }
        generation += 1
        queue = songs
        index = start
        failures = 0
        message = nil
        let mine = generation
        Task { await playCurrent(mine) }
    }

    private func address(of song: Song) async -> URL? {
        switch song.source {
        case .file(let name):
            let url = MusicShelf.shared.fileURL(name)
            return FileManager.default.fileExists(atPath: url.path) ? url : nil
        case .archive(let item, let url, _):
            if let url { return url }
            guard let (data, _) = try? await URLSession.shared.data(from: ArchiveMusic.metadataURL(id: item)) else { return nil }
            return ArchiveMusic.mp3URL(fromMetadata: data, id: item)
        }
    }

    private func playCurrent(_ mine: Int) async {
        // Some items cannot be played; try the next few before giving up.
        while failures < 5 {
            guard mine == generation, queue.indices.contains(index) else { return }
            let song = queue[index]
            let url = await address(of: song)
            guard mine == generation else { return }
            if let url {
                begin(song, url)
                return
            }
            failures += 1
            index = (index + 1) % queue.count
        }
        if mine == generation { giveUp() }
    }

    private func begin(_ song: Song, _ url: URL) {
        if BookPlayer.shared.isPlaying { BookPlayer.shared.pause() }
        AppleMusic.shared.stop()
        SoundPlayer.shared.leavesSessionAlone = true
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        try? AVAudioSession.sharedInstance().setActive(true)
        let p = player ?? AVPlayer()
        p.replaceCurrentItem(with: AVPlayerItem(url: url))
        p.volume = volume
        player = p
        track = song
        p.play()
        isPlaying = true
        RemoteControls.shared.use(.music)
        startTicker()
        updateNowPlaying()
    }

    private func giveUp() {
        stop()
        message = "Could not play any track. Check your connection."
    }

    func toggle() {
        guard let player else { return }
        if isPlaying {
            player.pause()
            ticker?.cancel()
        } else {
            try? AVAudioSession.sharedInstance().setActive(true)
            player.play()
            startTicker()
        }
        isPlaying.toggle()
        updateNowPlaying()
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
        ticker?.cancel()
        ticker = nil
        if player != nil {
            SoundPlayer.shared.leavesSessionAlone = false
            if RemoteControls.shared.player == .music { MPNowPlayingInfoCenter.default().nowPlayingInfo = nil }
        }
        player?.pause()
        player = nil
        track = nil
        isPlaying = false
        message = nil
        queue = []
    }

    // MARK: Every second while playing

    private func startTicker() {
        ticker?.cancel()
        ticker = Task { [weak self] in
            var hasPlayed = false
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self, !Task.isCancelled else { return }
                await self.tick(&hasPlayed)
            }
        }
    }

    private func tick(_ hasPlayed: inout Bool) async {
        guard let player, let item = player.currentItem, isPlaying else { return }
        if item.status == .failed {
            failures += 1
            if failures >= 5 { giveUp() } else { await next() }
            return
        }
        switch player.timeControlStatus {
        case .playing:
            if !hasPlayed {
                hasPlayed = true
                failures = 0
                updateNowPlaying() // the length is known now
            }
        case .paused where hasPlayed:
            let length = item.duration.seconds
            if length.isFinite, player.currentTime().seconds >= length - 1 {
                await next()
            } else {
                // A call, or headphones taken out.
                isPlaying = false
                ticker?.cancel()
                updateNowPlaying()
            }
        default: break
        }
    }

    private func updateNowPlaying() {
        guard let track else { return }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artist,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: player?.currentTime().seconds ?? 0,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
        if let length = player?.currentItem?.duration.seconds, length.isFinite, length > 0 { info[MPMediaItemPropertyPlaybackDuration] = length }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}
