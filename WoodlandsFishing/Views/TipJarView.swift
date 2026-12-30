import SwiftUI
import StoreKit

/// In-app tip jar. Presents the three consumable tip products from
/// TipJarStore and drives the purchase flow.
struct TipJarView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var store = TipJarStore()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    header
                    if store.products.isEmpty {
                        emptyState
                    } else {
                        productList
                    }
                    if let purchasedID = store.lastPurchasedProductID {
                        thankYouCard(for: purchasedID)
                    }
                    footer
                }
                .padding(.vertical, 24)
                .padding(.horizontal)
            }
            .background(Color.fgBone.ignoresSafeArea())
            .navigationTitle("Tip Jar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                await store.load()
            }
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            FGAppMark(size: 84)
            Text("Support the guide")
                .font(.fgDisplayMd)
                .foregroundStyle(Color.fgInk)
            Text("If the guide has helped you find a place to fish, a small tip helps pay for keeping it up to date.")
                .font(.subheadline)
                .foregroundStyle(Color.fgSlate)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
        .padding(.top, 4)
    }

    private var productList: some View {
        VStack(spacing: 12) {
            ForEach(store.products, id: \.id) { product in
                Button {
                    Task { await store.purchase(product) }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(product.displayName)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.fgInk)
                            Text(product.description)
                                .font(.caption)
                                .foregroundStyle(Color.fgSlate)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer()
                        Text(product.displayPrice)
                            .font(.headline)
                            .foregroundStyle(Color.fgOnAmber)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Color.fgAmber, in: .capsule)
                    }
                    .padding(14)
                    .background(Color.fgKraft, in: .rect(cornerRadius: FG.radius.md))
                }
                .buttonStyle(.plain)
                .disabled(store.isPurchasing)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Text("Tip options aren't available right now.")
                .font(.subheadline.weight(.medium))
            Text("Check your connection or try again in a moment.")
                .font(.caption)
                .foregroundStyle(Color.fgSlate)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 20)
    }

    private func thankYouCard(for productID: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(Color.fgPine)
            VStack(alignment: .leading, spacing: 2) {
                Text("Thanks for the tip!")
                    .font(.subheadline.weight(.semibold))
                Text("It helps keep the guide going.")
                    .font(.caption)
                    .foregroundStyle(Color.fgSlate)
            }
            Spacer()
        }
        .padding(14)
        .background(Color.fgKraft, in: .rect(cornerRadius: FG.radius.md))
    }

    private var footer: some View {
        Text("Tips are one-time purchases handled by Apple. They don't unlock anything. The whole app stays free.")
            .font(.caption)
            .foregroundStyle(Color.fgSlate)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 8)
    }
}
