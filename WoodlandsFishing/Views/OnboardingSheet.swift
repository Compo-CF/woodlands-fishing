import SwiftUI

/// First-launch welcome: what the pins mean and the two rules people get wrong. Can be reopened from
/// the About sheet. ContentView asks for location after it closes, so nothing covers it.
struct OnboardingSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(SpotStore.self) private var store

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: FG.space.xxl) {
                VStack(alignment: .leading, spacing: FG.space.sm) {
                    FGAppMark(size: 72)
                    Text("Find a place to fish near The Woodlands")
                        .font(.fgDisplayLg)
                        .foregroundStyle(Color.fgInk)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(store.spots.count) ponds, lakes, creeks and boat ramps, with the rules for each one.")
                        .font(.body)
                        .foregroundStyle(Color.fgSlate)
                }
                VStack(alignment: .leading, spacing: FG.space.md) {
                    FGSectionHeader(title: "What the pins mean")
                    legendRow(.publicOpen, "Anyone can fish here.")
                    legendRow(.publicLimited, "Open to the public with limits, such as part of the bank, a fee or set hours.")
                    legendRow(.privateContact, "Ask the owner or manager first.")
                    legendRow(.privateNoAccess, "Residents only. Shown so you don't waste a trip.")
                }
                VStack(alignment: .leading, spacing: FG.space.md) {
                    FGSectionHeader(title: "Before you go")
                    note("doc.text", "If you are 17 or older you need a Texas freshwater license.")
                    note("arrow.triangle.2.circlepath", "Most Township ponds are catch and release. Each spot page says so.")
                    note("location", "Allow location to sort spots by distance. The app does not send your location to us.")
                }
            }
            .padding(FG.space.xxl)
        }
        .background(Color.fgBone.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            FGButton(title: "See the map") { dismiss() }
                .padding(.horizontal, FG.space.xxl)
                .padding(.vertical, FG.space.md)
                .background(Color.fgBone)
        }
    }

    private func legendRow(_ access: AccessType, _ text: String) -> some View {
        HStack(alignment: .top, spacing: FG.space.md) {
            Circle()
                .fill(access.pinColor)
                .frame(width: 14, height: 14)
                .padding(.top, 4)
            VStack(alignment: .leading, spacing: 2) {
                Text(access.displayName)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.fgInk)
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(Color.fgSlate)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func note(_ icon: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: FG.space.md) {
            Image(systemName: icon)
                .foregroundStyle(Color.fgDeepLake)
                .frame(width: 22)
                .accessibilityHidden(true)
            Text(text)
                .font(.body)
                .foregroundStyle(Color.fgInk)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
