import SwiftUI

struct MapTabView: View {
    @Environment(SpotStore.self) private var store
    @Environment(LocationManager.self) private var locationManager
    @Environment(UserDataStore.self) private var userData
    @State private var selectedSpot: FishingSpot?
    @State private var showingAbout = false

    private let bannerAdUnitID = "ca-app-pub-1927040492403163/4580765066"

    var body: some View {
        @Bindable var store = store
        let spots = store.filteredSpots(favoriteIDs: userData.favoriteSpotIDs)
        NavigationStack {
            ClusteredMapView(
                spots: spots,
                favoriteIDs: userData.favoriteSpotIDs,
                selectedSpot: $selectedSpot
            )
            .ignoresSafeArea(edges: .horizontal)
            .background(Color.fgBone.ignoresSafeArea())
            .overlay {
                if spots.isEmpty {
                    Text("No spots match these filters.")
                        .font(.fgBodyBold)
                        .foregroundStyle(Color.fgInk)
                        .fgCard()
                        .padding(FG.space.xxl)
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                FilterBar(filter: $store.filter, shown: spots.count, total: store.spots.count)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !ScreenshotMode.isOn {
                    BannerAdView(adUnitID: bannerAdUnitID)
                        .frame(height: 50)
                        .frame(maxWidth: .infinity)
                        .background(Color.fgBone)
                }
            }
            .sheet(item: $selectedSpot) { spot in
                NavigationStack {
                    SpotDetailView(spot: spot)
                }
                .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showingAbout) {
                AboutSheet()
            }
            .onAppear {
                // On first launch the welcome sheet is up; ContentView asks once it closes.
                if userData.hasSeenOnboarding, locationManager.authorizationStatus == .notDetermined {
                    locationManager.requestPermission()
                }
            }
            .navigationTitle("Woodlands Fishing Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.fgBone, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAbout = true
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.title3)
                    }
                    .accessibilityLabel("About this app")
                }
            }
        }
    }
}
