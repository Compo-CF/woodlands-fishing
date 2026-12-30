import SwiftUI

/// Search plus filter chips, shown at the top of both the Map and Spots tabs. Both tabs share one
/// filter, so both show it, with the match count and a Clear button whenever something is on.
struct FilterBar: View {
    @Binding var filter: SpotFilter
    let shown: Int
    let total: Int

    @FocusState private var searchFocused: Bool

    // The species that appear most often. Rarer ones can still be found by search.
    private let speciesChips: [(Species, String)] = [
        (.largemouthBass, "Bass"), (.channelCatfish, "Catfish"), (.crappie, "Crappie"),
        (.bluegill, "Bluegill"), (.whiteBass, "White bass"),
    ]

    var body: some View {
        VStack(spacing: FG.space.sm) {
            searchField
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: FG.space.sm) {
                    ToggleChip(title: "Favorites", symbol: "heart.fill", isOn: $filter.favoritesOnly)
                    ToggleChip(title: "Trout stocked", symbol: "fish.fill", isOn: $filter.troutOnly)
                    ToggleChip(title: "Open to all", isOn: $filter.publicOnly)
                    ToggleChip(title: "Can keep fish", isOn: $filter.keepFishOnly)
                    ToggleChip(title: "Bank fishing", isOn: $filter.bankOnly)
                    ToggleChip(title: "Kayak", isOn: $filter.boatOnly)
                    ToggleChip(title: "Boat ramp", isOn: $filter.rampOnly)
                    ForEach(speciesChips, id: \.0) { species, title in
                        ToggleChip(title: title, isOn: speciesBinding(species))
                    }
                }
                .padding(.horizontal, FG.space.lg)
                .padding(.vertical, 1)
            }
            if filter.activeCount > 0 {
                HStack {
                    Text("\(shown) of \(total) spots")
                        .font(.fgCaptionBold)
                        .foregroundStyle(Color.fgInk)
                    Spacer()
                    Button("Clear all") {
                        filter = SpotFilter()
                        searchFocused = false
                    }
                    .font(.fgCaptionBold)
                    .foregroundStyle(Color.fgDeepLake)
                }
                .padding(.horizontal, FG.space.lg)
            }
        }
        .padding(.vertical, FG.space.sm)
        .background(Color.fgBone)
        .overlay(alignment: .bottom) { FGHairline() }
    }

    private var searchField: some View {
        HStack(spacing: FG.space.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.fgSlate)
            TextField("Name, village or fish", text: $filter.searchText)
                .font(.fgBody)
                .foregroundStyle(Color.fgInk)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($searchFocused)
            if !filter.searchText.isEmpty {
                Button {
                    filter.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.fgSlate)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, FG.space.md)
        .padding(.vertical, 10)
        .background(Color.fgKraft, in: .capsule)
        .padding(.horizontal, FG.space.lg)
    }

    private func speciesBinding(_ species: Species) -> Binding<Bool> {
        Binding {
            filter.selectedSpecies.contains(species)
        } set: { on in
            if on { filter.selectedSpecies.insert(species) } else { filter.selectedSpecies.remove(species) }
        }
    }
}

private struct ToggleChip: View {
    let title: String
    var symbol: String? = nil
    @Binding var isOn: Bool

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            FGChip(text: title, leadingSymbol: symbol, style: isOn ? .filled : .outlined)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
