import SwiftUI
import PonumikaCore

@main
struct PonumikaApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        Text("Ponumika")
            .font(.title)
    }
}
