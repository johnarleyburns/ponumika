import MediaPlayer

/// Lock screen, Control Center and headphone buttons. They go to whichever player
/// started last, so books and music never both answer.
@MainActor
final class RemoteControls {
    static let shared = RemoteControls()
    enum Player { case book, music }
    private(set) var player = Player.book
    private var isSetUp = false

    func use(_ new: Player) {
        player = new
        let c = MPRemoteCommandCenter.shared()
        if !isSetUp { setUp(c) }
        c.skipForwardCommand.isEnabled = new == .book
        c.skipBackwardCommand.isEnabled = new == .book
        c.nextTrackCommand.isEnabled = new == .music
    }

    private func setUp(_ c: MPRemoteCommandCenter) {
        isSetUp = true
        c.playCommand.addTarget { @Sendable _ in
            Task { @MainActor in RemoteControls.shared.setPlaying(true) }
            return .success
        }
        c.pauseCommand.addTarget { @Sendable _ in
            Task { @MainActor in RemoteControls.shared.setPlaying(false) }
            return .success
        }
        c.togglePlayPauseCommand.addTarget { @Sendable _ in
            Task { @MainActor in RemoteControls.shared.toggle() }
            return .success
        }
        c.skipBackwardCommand.preferredIntervals = [15]
        c.skipBackwardCommand.addTarget { @Sendable _ in
            Task { @MainActor in BookPlayer.shared.skip(-15) }
            return .success
        }
        c.skipForwardCommand.preferredIntervals = [15]
        c.skipForwardCommand.addTarget { @Sendable _ in
            Task { @MainActor in BookPlayer.shared.skip(15) }
            return .success
        }
        c.nextTrackCommand.addTarget { @Sendable _ in
            Task { @MainActor in await MusicPlayer.shared.next() }
            return .success
        }
    }

    private func toggle() {
        switch player {
        case .book: BookPlayer.shared.toggle()
        case .music: MusicPlayer.shared.toggle()
        }
    }

    private func setPlaying(_ on: Bool) {
        let isOn = player == .book ? BookPlayer.shared.isPlaying : MusicPlayer.shared.isPlaying
        if isOn != on { toggle() }
    }
}
