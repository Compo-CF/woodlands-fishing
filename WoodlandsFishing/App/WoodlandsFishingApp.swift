import SwiftUI
import GoogleMobileAds
import AppTrackingTransparency

@main
struct WoodlandsFishingApp: App {
    @State private var store = SpotStore()
    @State private var locationManager = LocationManager()
    @State private var userData = UserDataStore()
    @State private var showSplash = !ScreenshotMode.isOn

    init() {
        // Cap ad content to a rating suitable for a general-audience fishing
        // app. Without this, AdMob's default targeting can serve adult/
        // dating/suggestive creative. Must be set before start() — applies
        // to every ad request for the lifetime of the process.
        GADMobileAds.sharedInstance().requestConfiguration.maxAdContentRating = .general
        // Initialize Google Mobile Ads SDK. Ads start loading immediately;
        // the BannerAdView call sites kick off individual requests when shown.
        if !ScreenshotMode.isOn { GADMobileAds.sharedInstance().start(completionHandler: nil) }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .environment(store)
                    .environment(locationManager)
                    .environment(userData)
                    .onAppear {
                        if ScreenshotMode.screen == "detail" {
                            store.pendingDeepLinkedSpotID = store.spots.first { $0.name == "Lake Paloma" }?.id
                        }
                        if ScreenshotMode.screen == "detail2" {
                            store.pendingDeepLinkedSpotID = store.spots.first { $0.name == "Dennis Johnston Park Pond" }?.id
                        }
                        if ScreenshotMode.screen == "trout" { store.pendingSeasonID = "trout" }
                    }
                    .onChange(of: locationManager.location) { _, newValue in
                        store.userLocation = newValue
                    }
                    .onOpenURL { url in
                        // Handles woodlandsfishing://spot/<uuid> from external
                        // sources like Messages, Notes, or another app.
                        // woodlandsfishing://season/<id> opens a seasonal
                        // collection (App Store In-App Event deep link);
                        // ://winter is the 2.1 link for the "winter" season.
                        guard url.scheme == "woodlandsfishing" else { return }
                        if url.host == "winter" {
                            store.pendingSeasonID = "winter"
                            return
                        }
                        if url.host == "season" {
                            let id = url.lastPathComponent
                            if !id.isEmpty, id != "/" { store.pendingSeasonID = id }
                            return
                        }
                        guard url.host == "spot" else { return }
                        guard let id = UUID(uuidString: url.lastPathComponent) else { return }
                        store.pendingDeepLinkedSpotID = id
                    }
                    .task(id: locationManager.authorizationStatus) {
                        // Chain the App Tracking Transparency request to fire
                        // AFTER the location-permission prompt is resolved.
                        // iOS 17/18 suppresses one system prompt when another
                        // is already up, and the map's location prompt fires
                        // first — so a pure time-based ATT request gets
                        // silently dropped on first launch. Sequencing them
                        // via .task(id:) on the location authorization status
                        // guarantees the ATT prompt actually appears.
                        //
                        // Flow on first launch:
                        //   1. authorizationStatus == .notDetermined → return
                        //   2. user responds to the location prompt
                        //   3. authorizationStatus changes → .task(id:) re-fires
                        //   4. brief breathing room, then ATT prompt appears
                        guard !ScreenshotMode.isOn, locationManager.authorizationStatus != .notDetermined else { return }
                        try? await Task.sleep(nanoseconds: 700_000_000)
                        if ATTrackingManager.trackingAuthorizationStatus == .notDetermined {
                            _ = await ATTrackingManager.requestTrackingAuthorization()
                        }
                    }

                if showSplash {
                    SplashView()
                        .transition(.opacity)
                        .task {
                            // Hold the splash long enough for its own animation
                            // to finish, then fade out. ContentView loads data
                            // in the background during this window.
                            try? await Task.sleep(for: .milliseconds(1400))
                            withAnimation(.easeOut(duration: 0.5)) {
                                showSplash = false
                            }
                        }
                        .allowsHitTesting(false)
                }
            }
        }
    }
}
