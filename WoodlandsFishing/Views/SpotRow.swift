import SwiftUI
import CoreLocation

struct SpotRow: View {
    let spot: FishingSpot
    @Environment(SpotStore.self) private var store
    @Environment(UserDataStore.self) private var userData

    var body: some View {
        HStack(alignment: .top, spacing: FG.space.md) {
            Circle()
                .fill(spot.access.pinColor)
                .frame(width: 12, height: 12)
                .padding(.top, 5)
                .accessibilityLabel(spot.access.displayName)
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(spot.name)
                        .font(.system(.headline, design: .serif))
                        .foregroundStyle(Color.fgInk)
                    if userData.isFavorite(spot.id) {
                        Image(systemName: "heart.fill")
                            .font(.caption2)
                            .foregroundStyle(Color.fgAmber)
                            .accessibilityLabel("Favorite")
                    }
                }
                Text(spot.manager)
                    .font(.caption)
                    .foregroundStyle(Color.fgSlate)
                    .lineLimit(1)
                Text(facts)
                    .font(.caption)
                    .foregroundStyle(Color.fgSlate)
                    .lineLimit(1)
                if let trout = spot.troutNote() {
                    Label(trout, systemImage: "fish.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.fgDeepLake)
                }
            }
            Spacer(minLength: FG.space.sm)
            if let distanceText {
                Text(distanceText)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(Color.fgSlate)
                    .padding(.top, 3)
            }
        }
        .padding(.vertical, 4)
    }

    private var facts: String {
        if spot.access == .privateNoAccess { return "Residents only" }
        var parts: [String] = [spot.catchAndReleaseOnly ? "Catch & release" : "Can keep fish"]
        switch spot.boatAccess {
        case .kayakCanoe: parts.append("Kayak")
        case .trailerRamp: parts.append("Boat ramp")
        case .none: break
        }
        if spot.access == .publicLimited { parts.append("Limited access") }
        return parts.joined(separator: " · ")
    }

    private var distanceText: String? {
        guard let userLocation = store.userLocation else { return nil }
        let miles = spot.distance(from: userLocation) / 1609.34
        return String(format: "%.1f mi", miles)
    }
}
