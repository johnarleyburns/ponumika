import AVFoundation

/// Speaks tips aloud (Voice guidance). On-device speech only; nothing is sent anywhere.
/// It lowers other audio while it talks instead of stopping it.
@MainActor
final class Speaker {
    static let shared = Speaker()
    private let synth = AVSpeechSynthesizer()

    /// Voice speed from Coaching style: 0.85 slow, 0.95 normal, 1.1 fast.
    private var speed: Double {
        let v = UserDefaults.standard.double(forKey: "coach.speed")
        return v == 0 ? 0.95 : v
    }

    var isSpeaking: Bool { synth.isSpeaking }

    func say(_ text: String) {
        #if os(iOS)
        // A book that is playing keeps its own session, or the lock screen loses it.
        if !BookPlayer.shared.isPlaying, !BookReader.shared.isReading, !RadioPlayer.shared.isPlaying {
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio,
                                                             options: [.mixWithOthers, .duckOthers])
        }
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif
        synth.stopSpeaking(at: .immediate)
        let u = AVSpeechUtterance(string: text)
        u.rate = Float(speed) * AVSpeechUtteranceDefaultSpeechRate
        u.voice = AVSpeechSynthesisVoice(language: AVSpeechSynthesisVoice.currentLanguageCode())
        synth.speak(u)
    }

    func stop() {
        synth.stopSpeaking(at: .immediate)
        #if os(iOS)
        // Leave the session alone while music is playing.
        if !MusicPlayer.shared.isPlaying, !BookPlayer.shared.isPlaying, !BookReader.shared.isReading, !RadioPlayer.shared.isPlaying {
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
        #endif
    }
}
