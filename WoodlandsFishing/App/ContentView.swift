import SwiftUI
import StoreKit

struct ContentView: View {
    @Environment(SpotStore.self) private var store
    @Environment(UserDataStore.self) private var userData
    @Environment(LocationManager.self) private var locationManager
    @Environment(\.requestReview) private var requestReview
    @State private var selectedTab: Int = 0
    @State private var showingOnboarding = false
    @State private var showingKofiPrompt = false
    @State private var showingTipJar = false
    @State private var presentedSeason: Season?
    @State private var hasRecordedLaunch = false

    var body: some View {
        TabView(selection: $selectedTab) {
            MapTabView()
                .tabItem { Label("Map", systemImage: "map") }
                .tag(0)
            ListTabView()
                .tabItem { Label("Spots", systemImage: "list.bullet") }
                .tag(1)
            PermitsTabView()
                .tabItem { Label("Permits", systemImage: "doc.text") }
                .tag(2)
        }
        .tint(Color.fgDeepLake)
        .sheet(isPresented: $showingOnboarding, onDismiss: {
            userData.hasSeenOnboarding = true
            if locationManager.authorizationStatus == .notDetermined {
                locationManager.requestPermission()
            }
            // A winter deep link that arrived during onboarding opens now.
            presentPendingSeason()
        }) {
            OnboardingSheet()
        }
        .sheet(isPresented: $showingTipJar) {
            TipJarView()
        }
        .sheet(item: $presentedSeason, onDismiss: {
            store.pendingSeasonID = nil
        }) { season in
            SeasonCollectionView(season: season)
        }
        .onChange(of: store.pendingSeasonID) { _, _ in
            guard !showingOnboarding else { return }
            presentPendingSeason()
        }
        .onChange(of: store.seasons) { _, _ in
            // A deep link can arrive before Seasons.json has loaded.
            if presentedSeason == nil, !showingOnboarding { presentPendingSeason() }
        }
        .alert("Support the guide?", isPresented: $showingKofiPrompt) {
            Button("Not now", role: .cancel) {
                userData.markKofiPromptShown()
            }
            Button("Leave a tip") {
                userData.markKofiPromptShown()
                // In-app purchase tips only (App Review 3.1.1).
                showingTipJar = true
            }
        } message: {
            Text("One local angler builds and updates this app. If it has been useful, a small tip helps keep the spot list up to date.")
        }
        .onChange(of: store.pendingDeepLinkedSpotID) { _, newValue in
            if newValue != nil {
                // Switch to the Spots tab so ListTabView can push the
                // detail view onto its own navigation stack.
                selectedTab = 1
            }
        }
        .onAppear {
            guard !hasRecordedLaunch else { return }
            hasRecordedLaunch = true
            if ScreenshotMode.isOn {
                if ScreenshotMode.screen == "spots" { selectedTab = 1 }
                if ScreenshotMode.screen == "permits" { selectedTab = 2 }
                if ScreenshotMode.screen == "welcome" { showingOnboarding = true }
                if ScreenshotMode.screen == "tips" { showingTipJar = true }
                return
            }
            userData.recordAppLaunch()
            if !userData.hasSeenOnboarding {
                showingOnboarding = true
            } else if userData.shouldAskForRating(version: appVersion) {
                Task {
                    try? await Task.sleep(for: .seconds(3))
                    // Not on top of a sheet or an opened link.
                    guard presentedSeason == nil, !showingTipJar else { return }
                    userData.markRatingAsked(version: appVersion)
                    requestReview()
                }
            } else if userData.shouldShowKofiPrompt {
                // Brief delay so the prompt doesn't appear instantly on
                // cold launch — gives the app a beat to settle before
                // interrupting the user.
                Task {
                    try? await Task.sleep(for: .seconds(1.5))
                    showingKofiPrompt = true
                }
            }
        }
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    }

    private func presentPendingSeason() {
        guard let id = store.pendingSeasonID,
              let season = store.seasons.first(where: { $0.id == id }) else { return }
        showingTipJar = false
        presentedSeason = season
    }
}
