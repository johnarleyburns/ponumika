import Observation
import PonumikaCore
import SwiftUI
import WatchConnectivity

/// Sends books, episodes and your music to the Watch, and keeps the place the same on both.
@MainActor @Observable
final class WatchAudioLink {
    static let shared = WatchAudioLink()

    /// What was sent and not removed since, by id.
    private(set) var onWatch: Set<String>

    private init() { onWatch = Set(UserDefaults.standard.stringArray(forKey: "watch.audio") ?? []) }

    /// A Watch with Ponumika on it.
    var canSend: Bool {
        WCSession.isSupported() && WCSession.default.activationState == .activated
            && WCSession.default.isPaired && WCSession.default.isWatchAppInstalled
    }

    func send(_ item: ShelvedBook) {
        guard canSend, let data = WatchAudio.pack(item) else { return }
        WCSession.default.transferUserInfo(["watchAudio": data])
        onWatch.insert(item.id)
        save()
    }

    /// Your songs, with a copy of each of your own files.
    func sendMusic(_ songs: [Song], title: String) {
        guard canSend else { return }
        let item = WatchAudio.item(of: songs, title: title, at: Date())
        send(item)
        let onTheirWay = Set(WCSession.default.outstandingFileTransfers.compactMap { $0.file.metadata?["audioFile"] as? String })
        // The system keeps each transfer until the Watch has it.
        for part in item.partsAhead() where WatchAudio.isOwnFile(part.url) {
            let name = WatchAudio.fileName(part.url)
            let file = MusicShelf.shared.fileURL(name)
            guard !onTheirWay.contains(name), FileManager.default.fileExists(atPath: file.path) else { continue }
            WCSession.default.transferFile(file, metadata: ["audioFile": name])
        }
    }

    func remove(_ id: String) {
        guard WCSession.isSupported() else { return }
        WCSession.default.transferUserInfo(["watchAudioRemove": id])
        forget(id)
    }

    /// Taken off on the Watch itself.
    func forget(_ id: String) {
        onWatch.remove(id)
        save()
    }

    /// You listened here: the Watch goes on from the same place.
    func sendPlace(_ b: ShelvedBook) {
        guard onWatch.contains(b.id), canSend, let data = try? JSONEncoder().encode(HeardUpdate(b)) else { return }
        WCSession.default.transferUserInfo(["heard": data])
    }

    private func save() { UserDefaults.standard.set(onWatch.sorted(), forKey: "watch.audio") }
}

/// Send to the Watch, or take it off again. Nothing without a Watch.
struct WatchAudioButton: View {
    let id: String
    let send: () -> Void
    @State private var link = WatchAudioLink.shared

    var body: some View {
        if link.canSend {
            if link.onWatch.contains(id) {
                HStack {
                    Label("On your Watch", systemImage: "applewatch")
                    Spacer()
                    Menu("Change") {
                        Button("Send again", action: send)
                        Button("Remove from the Watch", role: .destructive) { link.remove(id) }
                    }
                }
            } else {
                Button(action: send) { Label("Send to Watch", systemImage: "applewatch") }
            }
        }
    }
}
