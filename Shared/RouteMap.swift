import MapKit
import PonumikaCore
import SwiftUI

/// The route on an Apple map. Live, it follows the walk and holds still until the
/// walker nears the edge.
struct RouteMap: View {
    let points: [RoutePoint]
    let live: Bool
    let tokens: Tokens
    @State private var frame: LiveRoute.Frame?
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)

    var body: some View {
        let line = LiveRoute.thinned(points)
        Map(position: $position, interactionModes: []) {
            if live { UserAnnotation() }
            if line.count > 1 {
                MapPolyline(coordinates: line.map(Self.coordinate))
                    .stroke(tokens.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            }
            if let start = line.first {
                Annotation("Start", coordinate: Self.coordinate(start)) {
                    Circle().fill(tokens.onGradient).frame(width: 9, height: 9)
                }
                .annotationTitles(.hidden)
            }
        }
        .onAppear { follow() }
        .onChange(of: points.count) { follow() }
    }

    private func follow() {
        guard let next = LiveRoute.frame(around: points, current: frame), next != frame else { return }
        frame = next
        position = .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: next.latitude, longitude: next.longitude),
            span: MKCoordinateSpan(latitudeDelta: next.latitudeSpan, longitudeDelta: next.longitudeSpan)))
    }

    private static func coordinate(_ p: RoutePoint) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: p.lat, longitude: p.lon)
    }
}
