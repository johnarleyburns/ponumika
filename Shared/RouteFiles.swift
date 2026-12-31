import Foundation
import PonumikaCore

extension RouteStorage {
    /// The app's own routes folder. Local only.
    static let app: RouteStorage = {
        let base = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                 appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        return RouteStorage(directory: base.appendingPathComponent("routes", isDirectory: true))
    }()
}
