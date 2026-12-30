import SwiftUI

/// Field Guide weather card. Big serif temperature, condition line, 2x2 mono
/// data grid for pressure/wind/sunrise/sunset. Says so
/// plainly when conditions cannot be loaded.
struct WeatherCard: View {
    let latitude: Double
    let longitude: Double
    let refreshToken: UUID

    @State private var snapshot: WeatherService.Snapshot?
    @State private var fetchedAt: Date?
    @State private var didFail = false

    var body: some View {
        Group {
            if let snapshot, let fetchedAt {
                loaded(snapshot, fetchedAt: fetchedAt)
            } else if didFail {
                Text("Conditions are not available right now. Pull down to try again.")
                    .font(.fgBodySm)
                    .foregroundStyle(Color.fgSlate)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fgCard(fill: .fgKraft)
            } else {
                placeholder
            }
        }
        .task(id: refreshToken) {
            do {
                snapshot = try await WeatherService.fetch(latitude: latitude, longitude: longitude)
                fetchedAt = .now
                didFail = false
            } catch {
                didFail = true
            }
        }
    }

    private func loaded(_ snap: WeatherService.Snapshot, fetchedAt: Date) -> some View {
        VStack(alignment: .leading, spacing: FG.space.lg) {
            // Hero: big serif temperature + condition line
            HStack(alignment: .top, spacing: FG.space.lg) {
                VStack(alignment: .leading, spacing: FG.space.xs) {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(Int(snap.temperatureF.rounded()))")
                            .font(.system(size: 64, weight: .bold, design: .serif))
                            .foregroundStyle(Color.fgInk)
                        Text("°F")
                            .font(.fgSerifItalic)
                            .foregroundStyle(Color.fgSlate)
                    }
                    Text(snap.condition)
                        .font(.fgSerifItalic)
                        .foregroundStyle(Color.fgSlate)
                }
                Spacer()
                Image(systemName: snap.conditionSymbol)
                    .font(.system(size: 36, weight: .regular))
                    .foregroundStyle(iconColor(snap))
                    .accessibilityHidden(true)
            }

            FGHairline()

            // 2x2 mono data grid
            HStack(alignment: .top, spacing: FG.space.xl) {
                if let pressure = snap.pressureInHg {
                    FGDataRow(label: "Pressure", value: String(format: "%.2f", pressure), monoValue: true)
                }
                FGDataRow(
                    label: "Wind",
                    value: "\(snap.windMph) \(snap.windCardinal)",
                    monoValue: true
                )
                if let sunrise = snap.sunrise {
                    FGDataRow(
                        label: "Sunrise",
                        value: sunrise.formatted(date: .omitted, time: .shortened),
                        monoValue: true
                    )
                }
                if let sunset = snap.sunset {
                    FGDataRow(
                        label: "Sunset",
                        value: sunset.formatted(date: .omitted, time: .shortened),
                        monoValue: true
                    )
                }
            }

            Text("National Weather Service · Updated \(fetchedAt.formatted(date: .omitted, time: .shortened))")
                .font(.fgMicro)
                .foregroundStyle(Color.fgSlate)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(snap.summary)
        }
        .fgCard(fill: .fgKraft)
    }

    private var placeholder: some View {
        HStack(spacing: FG.space.md) {
            ProgressView()
                .tint(Color.fgSlate)
            Text("Loading current conditions…")
                .font(.fgBodySm)
                .foregroundStyle(Color.fgSlate)
            Spacer()
        }
        .fgCard(fill: .fgKraft)
    }

    private func iconColor(_ snap: WeatherService.Snapshot) -> Color {
        switch snap.conditionSymbol {
        case "cloud.bolt.rain.fill": .fgRust
        case "cloud.rain.fill", "cloud.sleet.fill", "cloud.snow.fill": .fgDeepLake
        case "cloud.fill", "cloud.fog.fill": .fgSlate
        default: .fgAmber
        }
    }
}
