import SwiftUI

struct PermitsTabView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: FG.space.xxl) {
                    PermitSection(
                        title: "Texas freshwater license",
                        facts: [("Resident", "$30"), ("Non-resident", "$58"), ("Senior 65+", "$12")],
                        paragraphs: [
                            "Anyone 17 or older needs one to fish public water in Texas. Residents born before January 1, 1931 are exempt.",
                            "You do not need a license to fish from the bank or a pier inside a Texas State Park, or on fully enclosed private water with the landowner's permission.",
                        ],
                        linkTitle: "Buy a license at TPWD",
                        linkURL: "https://tpwd.texas.gov/regulations/outdoor-annual/licenses/fishing-licenses-stamps-tags-packages/fishing-licenses-and-packages"
                    )
                    PermitSection(
                        title: "Township ponds",
                        paragraphs: [
                            "The Woodlands Township has no fishing permit of its own. A state license is enough.",
                            "Most Township ponds are catch and release only. You can keep fish from Lake Woodlands, Lake Paloma and Bear Branch Reservoir.",
                            "Fishing is not allowed along the upper Waterway, east of the Riva Row Boat House.",
                        ],
                        linkTitle: "Township Parks & Recreation",
                        linkURL: "https://www.thewoodlandstownship-tx.gov/Departments/Parks-Recreation"
                    )
                    PermitSection(
                        title: "Lake Conroe",
                        paragraphs: [
                            "The state license covers you. The river authority does not require its own permit.",
                            "Largemouth bass must be at least 16 inches (14 statewide). The daily bag is 5 for all black bass combined. Release grass carp right away.",
                        ],
                        linkTitle: "Lake Conroe rules at TPWD",
                        linkURL: "https://tpwd.texas.gov/fishboat/fish/recreational/lakes/conroe/"
                    )
                    PermitSection(
                        title: "Stocked trout ponds",
                        paragraphs: [
                            "TPWD stocks rainbow trout in nearby park ponds each winter. The daily bag is 5 trout with no minimum length.",
                            "Community fishing lakes are pole and line only, with two poles per person.",
                        ],
                        linkTitle: "Stocking schedule at TPWD",
                        linkURL: "https://tpwd.texas.gov/fishboat/fish/management/stocking/trout_stocking.phtml"
                    )
                    PermitSection(
                        title: "W.G. Jones State Forest",
                        paragraphs: [
                            "There are two small ponds off FM 1488. This is a state forest and not a state park, so the park exemption does not apply. You need a freshwater license.",
                        ],
                        linkTitle: "W.G. Jones State Forest",
                        linkURL: "https://tfsweb.tamu.edu/about/state-forests-and-arboretums/wg-jones-state-forest/"
                    )
                    Text("Rules and fees change. Check the official source before you fish.")
                        .font(.fgCaption)
                        .foregroundStyle(Color.fgSlate)
                }
                .padding(FG.space.lg)
            }
            .background(Color.fgBone.ignoresSafeArea())
            .navigationTitle("Permits & Rules")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.fgBone, for: .navigationBar)
        }
    }
}

private struct PermitSection: View {
    let title: String
    var facts: [(String, String)] = []
    let paragraphs: [String]
    let linkTitle: String
    let linkURL: String

    var body: some View {
        VStack(alignment: .leading, spacing: FG.space.md) {
            FGSectionHeader(title: title)
            if !facts.isEmpty {
                HStack(alignment: .top, spacing: FG.space.xl) {
                    ForEach(facts, id: \.0) { FGDataRow(label: $0.0, value: $0.1) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .fgCard(fill: .fgKraft)
            }
            ForEach(paragraphs, id: \.self) { text in
                Text(text)
                    .font(.body)
                    .foregroundStyle(Color.fgInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let url = URL(string: linkURL) {
                Link(destination: url) {
                    Label(linkTitle, systemImage: "arrow.up.right")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.fgDeepLake)
                        .padding(.vertical, FG.space.xs)
                }
            }
        }
    }
}
