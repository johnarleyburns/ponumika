import MediaPlayer

/// Lock screen, Control Center and headphone buttons. They go to whichever player
/// started last, so books and music never both answer.
@MainActor
final class RemoteControls {
    static let shared = RemoteControls()
    enum Player { case book, music, reader, radio }
    private(set) var player = Player.book
    private var isSetUp = false
    private var targets: [(command: MPRemoteCommand, token: Any)] = []

    /// Apple Music answers the buttons itself. Ours are taken away, not only switched off:
    /// in Platterhead, switched-off ones also silenced Apple's.
    func release() {
        for t in targets { t.command.removeTarget(t.token) }
        targets = []
        isSetUp = false
        MPRemoteCommandCenter.shared().nextTrackCommand.isEnabled = true // a book turned it off
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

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
        targets.append((c.playCommand, c.playCommand.addTarget { @Sendable _ in
            Task { @MainActor in RemoteControls.shared.setPlaying(true) }
            return .success
        }))
        targets.append((c.pauseCommand, c.pauseCommand.addTarget { @Sendable _ in
            Task { @MainActor in RemoteControls.shared.setPlaying(false) }
            return .success
        }))
        targets.append((c.togglePlayPauseCommand, c.togglePlayPauseCommand.addTarget { @Sendable _ in
            Task { @MainActor in RemoteControls.shared.toggle() }
            return .success
        }))
        c.skipBackwardCommand.preferredIntervals = [15]
        targets.append((c.skipBackwardCommand, c.skipBackwardCommand.addTarget { @Sendable _ in
            Task { @MainActor in BookPlayer.shared.skip(-15) }
            return .success
        }))
        c.skipForwardCommand.preferredIntervals = [15]
        targets.append((c.skipForwardCommand, c.skipForwardCommand.addTarget { @Sendable _ in
            Task { @MainActor in BookPlayer.shared.skip(15) }
            return .success
        }))
        targets.append((c.nextTrackCommand, c.nextTrackCommand.addTarget { @Sendable _ in
            Task { @MainActor in await MusicPlayer.shared.next() }
            return .success
        }))
    }

    private func toggle() {
        switch player {
        case .book: BookPlayer.shared.toggle()
        case .music: MusicPlayer.shared.toggle()
        case .reader: BookReader.shared.toggle()
        case .radio: RadioPlayer.shared.toggle()
        }
    }

    private func setPlaying(_ on: Bool) {
        let isOn = switch player {
        case .book: BookPlayer.shared.isPlaying
        case .music: MusicPlayer.shared.isPlaying
        case .reader: BookReader.shared.isReading
        case .radio: RadioPlayer.shared.isPlaying
        }
        if isOn != on { toggle() }
    }
}
