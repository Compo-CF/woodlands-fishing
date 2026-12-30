import SwiftUI

/// Opened from the Map tab's info button: version, support, contact and privacy.
struct AboutSheet: View {
    static let contactEmail = "hello@afterhoursdevstudio.com"

    @Environment(\.dismiss) private var dismiss
    @State private var showingOnboardingReplay = false
    @State private var showingSubmitSpot = false
    @State private var showingTipJar = false

    private var versionString: String {
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
        let b = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
        return "Version \(v) (\(b))"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: FG.space.xxl) {
                    HStack(spacing: FG.space.lg) {
                        FGAppMark(size: 64)
                        VStack(alignment: .leading, spacing: FG.space.xs) {
                            Text("The Woodlands Fishing Guide")
                                .font(.fgDisplaySm)
                                .foregroundStyle(Color.fgInk)
                            Text(versionString)
                                .font(.fgCaption)
                                .foregroundStyle(Color.fgSlate)
                        }
                    }
                    VStack(spacing: 0) {
                        row("Suggest a spot or a fix", icon: "mappin.and.ellipse") { showingSubmitSpot = true }
                        FGHairline()
                        row("Leave a tip", icon: "cup.and.saucer") { showingTipJar = true }
                        FGHairline()
                        row("Show the welcome page", icon: "book") { showingOnboardingReplay = true }
                        FGHairline()
                        link("Contact", icon: "envelope", url: "mailto:\(Self.contactEmail)")
                        FGHairline()
                        link("Privacy policy", icon: "hand.raised", url: "https://afterhoursdevstudio.com/woodlands-fishing-guide/privacy/")
                    }
                    .fgCard(padding: FG.space.md, fill: .fgKraft)
                    Text("Spot information comes from public sources and field visits. Weather is from the National Weather Service. Rules and access can change, so check the official source linked on each spot. This app is not affiliated with The Woodlands Township or Texas Parks & Wildlife.")
                        .font(.fgCaption)
                        .foregroundStyle(Color.fgSlate)
                }
                .padding(FG.space.lg)
            }
            .background(Color.fgBone.ignoresSafeArea())
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showingOnboardingReplay) { OnboardingSheet() }
            .sheet(isPresented: $showingSubmitSpot) { SubmitSpotSheet() }
            .sheet(isPresented: $showingTipJar) { TipJarView() }
        }
    }

    private func row(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { rowLabel(title, icon: icon, trailing: "chevron.right") }
            .buttonStyle(.plain)
    }

    @ViewBuilder
    private func link(_ title: String, icon: String, url: String) -> some View {
        if let url = URL(string: url) {
            Link(destination: url) { rowLabel(title, icon: icon, trailing: "arrow.up.right") }
        }
    }

    private func rowLabel(_ title: String, icon: String, trailing: String) -> some View {
        HStack(spacing: FG.space.md) {
            Image(systemName: icon)
                .foregroundStyle(Color.fgDeepLake)
                .frame(width: 26)
            Text(title)
                .font(.body)
                .foregroundStyle(Color.fgInk)
            Spacer()
            Image(systemName: trailing)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.fgSlate)
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }
}
