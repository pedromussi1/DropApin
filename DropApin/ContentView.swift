import SwiftUI
import MapKit

struct ContentView: View {

    @StateObject private var locationManager = LocationManager()
    @StateObject private var pinStorage = PinStorage()

    @State private var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var route: MKRoute?
    @State private var isCalculatingRoute = false
    @State private var showRemoveConfirmation = false
    @State private var showShareSheet = false
    @State private var showTransportPicker = false

    var body: some View {
        ZStack(alignment: .bottom) {

            // MARK: Full-screen map
            Map(position: $cameraPosition) {
                UserAnnotation()

                if let pin = pinStorage.savedPin {
                    Annotation("My Spot", coordinate: pin) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(.red)
                            .background(Circle().fill(.white).padding(4))
                    }
                }

                if let route = route {
                    MapPolyline(route.polyline)
                        .stroke(.blue, lineWidth: 5)
                }
            }
            .mapControls {
                MapUserLocationButton()
                MapCompass()
                MapScaleView()
            }
            .ignoresSafeArea()

            // MARK: Bottom panel
            VStack(spacing: 10) {

                // Route info card
                if let route = route {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(formattedDistance(route.distance))
                                .font(.headline)
                            Text(formattedTime(route.expectedTravelTime))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("Clear Route") {
                            self.route = nil
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }
                    .padding(12)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }

                // Calculating spinner
                if isCalculatingRoute {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Calculating route…")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }

                // Navigate + Share row (only when pin exists)
                if pinStorage.savedPin != nil {
                    HStack(spacing: 12) {
                        Button(action: { showTransportPicker = true }) {
                            Label("Navigate Back", systemImage: "arrow.triangle.turn.up.right.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                        .controlSize(.large)

                        Button(action: { showShareSheet = true }) {
                            Label("Share", systemImage: "square.and.arrow.up")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.gray)
                        .controlSize(.large)
                    }
                }

                // Drop Pin + Remove row
                HStack(spacing: 12) {
                    Button(action: dropPin) {
                        Label(
                            pinStorage.savedPin == nil ? "Drop Pin Here" : "Move Pin Here",
                            systemImage: "mappin.and.ellipse"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .controlSize(.large)
                    .disabled(locationManager.currentLocation == nil)

                    if pinStorage.savedPin != nil {
                        Button(role: .destructive, action: { showRemoveConfirmation = true }) {
                            Label("Remove", systemImage: "trash")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .padding(.bottom, 24)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
        .onAppear {
            locationManager.requestPermission()
        }
        .confirmationDialog(
            "Remove the saved pin?",
            isPresented: $showRemoveConfirmation,
            titleVisibility: .visible
        ) {
            Button("Remove Pin", role: .destructive) {
                pinStorage.clearPin()
                route = nil
            }
            Button("Cancel", role: .cancel) { }
        }
        .confirmationDialog(
            "Get directions",
            isPresented: $showTransportPicker
        ) {
            Button("Walking")   { calculateRoute(transportType: .walking) }
            Button("Driving")   { calculateRoute(transportType: .automobile) }
            Button("Transit")   { calculateRoute(transportType: .transit) }
            Button("Cancel", role: .cancel) { }
        }
        .sheet(isPresented: $showShareSheet) {
            if let pin = pinStorage.savedPin {
                ShareSheet(items: [shareMessage(for: pin)])
                    .presentationDetents([.medium, .large])
            }
        }
    }

    // MARK: - Actions

    private func dropPin() {
        guard let location = locationManager.currentLocation else { return }
        pinStorage.savePin(at: location)
        route = nil
    }

    private func calculateRoute(transportType: MKDirectionsTransportType) {
        guard let pin = pinStorage.savedPin,
              let userLocation = locationManager.currentLocation else { return }

        isCalculatingRoute = true
        route = nil

        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: userLocation))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: pin))
        request.transportType = transportType

        MKDirections(request: request).calculate { response, _ in
            isCalculatingRoute = false
            route = response?.routes.first
        }
    }

    private func shareMessage(for pin: CLLocationCoordinate2D) -> String {
        "Here's the spot I saved in DropApin: http://maps.apple.com/?ll=\(pin.latitude),\(pin.longitude)&q=My+Saved+Spot"
    }

    // MARK: - Formatters

    private func formattedDistance(_ meters: Double) -> String {
        let formatter = MeasurementFormatter()
        formatter.unitOptions = .naturalScale
        formatter.numberFormatter.maximumFractionDigits = 1
        return formatter.string(from: Measurement(value: meters, unit: UnitLength.meters))
    }

    private func formattedTime(_ seconds: Double) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = .abbreviated
        return formatter.string(from: seconds) ?? ""
    }
}

// MARK: - UIActivityViewController bridge
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) { }
}
