import AVFoundation
import PonumikaCore

/// Plays the per-activity tones. They are rendered in memory (no audio files,
/// nothing downloaded) and mix with whatever else is playing instead of
/// stopping it.
@MainActor
final class SoundPlayer {
    static let shared = SoundPlayer()
    private var player: AVAudioPlayer?
    var isMuted = false
    /// A book or music is playing: a tone mixes in and leaves the audio session as it is.
    /// Changing it here would stop them when the screen locks.
    var leavesSessionAlone = false

    func play(_ event: SoundEvent, activityID: String, ignoringMute: Bool = false) {
        guard ignoringMute || (!isMuted && !UserDefaults.standard.bool(forKey: "sfx.off")), !ActivitySound.isSilent(activityID) else { return }
        let data = ToneRenderer.wav(ActivitySound.notes(for: activityID, event: event))
        #if os(iOS)
        if !leavesSessionAlone {
            try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            try? AVAudioSession.sharedInstance().setActive(true)
        }
        #endif
        player = try? AVAudioPlayer(data: data)
        player?.play()
    }
}
