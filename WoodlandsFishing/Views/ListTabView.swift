import SwiftUI

struct ListTabView: View {
    @Environment(SpotStore.self) private var store
    @Environment(UserDataStore.self) private var userData
    @State private var navigationPath: [FishingSpot] = []

    /// Look up the FishingSpot objects behind the recently-viewed ID list.
    /// Silently drops any IDs whose spots no longer exist in the current
    /// dataset (e.g. a spot removed via the remote-fetch update).
    private var recentlyViewedSpots: [FishingSpot] {
        userData.recentlyViewedSpotIDs.compactMap { id in
            store.spots.first(where: { $0.id == id })
        }
    }

    var body: some View {
        @Bindable var store = store
        let spots = store.sortedSpots(favoriteIDs: userData.favoriteSpotIDs)
        // Seasonal banners and history belong to browsing, not to a filtered result.
        let browsing = store.filter.activeCount == 0
        NavigationStack(path: $navigationPath) {
            List {
                if browsing && !store.activeSeasons.isEmpty {
                    Section {
                        ForEach(store.activeSeasons) { season in
                            let count = season.spots(from: store.spots).count
                            if count > 0 {
                                SeasonBanner(season: season, count: count) {
                                    store.pendingSeasonID = season.id
                                }
                                .listRowBackground(Color.fgKraft)
                            }
                        }
                    }
                }
                if !recentlyViewedSpots.isEmpty && browsing {
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(recentlyViewedSpots) { spot in
                                    NavigationLink(value: spot) {
                                        RecentSpotCard(spot: spot)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, FG.space.lg)
                        }
                        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                        .listRowBackground(Color.fgBone)
                        .listRowSeparator(.hidden)
                    } header: {
                        header("Recently viewed")
                    }
                }
                Section {
                    ForEach(spots) { spot in
                        NavigationLink(value: spot) {
                            SpotRow(spot: spot)
                        }
                        .listRowBackground(Color.fgBone)
                    }
                } header: {
                    if browsing {
                        header(store.userLocation == nil ? "All spots" : "All spots, nearest first")
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.fgBone)
            .scrollDismissesKeyboard(.immediately)
            .overlay {
                if spots.isEmpty { emptyState }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                FilterBar(filter: $store.filter, shown: spots.count, total: store.spots.count)
            }
            .navigationDestination(for: FishingSpot.self) { spot in
                SpotDetailView(spot: spot)
            }
            .navigationTitle("Spots")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.fgBone, for: .navigationBar)
        }
        // initial: a link that cold-launches the app sets the ID before this tab first appears.
        .onChange(of: store.pendingDeepLinkedSpotID, initial: true) { _, newValue in
            guard let id = newValue else { return }
            if let spot = store.spots.first(where: { $0.id == id }) {
                navigationPath = [spot]
            }
            // Clear the signal so subsequent identical deep links still fire.
            store.pendingDeepLinkedSpotID = nil
        }
    }
}

private extension ListTabView {
    func header(_ text: String) -> some View {
        Text(text)
            .font(.system(.headline, design: .serif))
            .foregroundStyle(Color.fgInk)
            .textCase(nil)
    }

    var emptyState: some View {
        ContentUnavailableView {
            Label(store.filter.favoritesOnly ? "No favorites here yet" : "No spots match", systemImage: "fish")
        } description: {
            Text(store.filter.favoritesOnly
                 ? "Tap the heart on a spot to save it, or clear the filters."
                 : "Try fewer filters or a different search.")
        } actions: {
            Button("Clear all") { store.filter = SpotFilter() }
        }
    }
}

/// Compact card used in the Recently Viewed horizontal scroll. Larger than
/// a list row so it reads at a glance from the tab; shows access-pin color,
/// name, and manager.
private struct RecentSpotCard: View {
    let spot: FishingSpot

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Circle()
                    .fill(spot.access.pinColor)
                    .frame(width: 8, height: 8)
                Text(spot.access.displayName)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.fgSlate)
                    .textCase(.uppercase)
            }
            Text(spot.name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.fgInk)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Text(spot.manager)
                .font(.caption)
                .foregroundStyle(Color.fgSlate)
                .lineLimit(1)
        }
        .frame(width: 170, alignment: .leading)
        .padding(12)
        .background(Color.fgKraft, in: .rect(cornerRadius: FG.radius.md))
    }
}
