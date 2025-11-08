//
//  ItemListScreen.swift
//  Pokedex
//
//  Created by Branimir Gregov on 07.11.2025..
//

import Foundation
import SwiftUI
import SwiftData

struct ItemListScreen: View {
    private let pageSize = 24
    private let threshold = 6
    
    @State private var items: [ItemSummary] = []
    @State private var isLoadingPage = false
    @State private var hasMorePages = true
    @State private var nextOffset = 0
    @State private var loadError: StoreError?

    @Environment(ItemStore.self) private var itemStore: ItemStore
    
    var body: some View {
        PagedGridView(
            items: $items,
            getNextPage: itemStore.getItemList(limit:offset:),
            columns: 2,
            columnSpacing: 16,
            rowSpacing: 16,
            gridPadding: 16
        ) { item in
            NavigationLink(value: AppRoute.itemDetails(id: item.id)) {
                ItemCard(item: item)
            }
        }
    }
}

// MARK: - View Builders -
private extension ItemListScreen {
    @ViewBuilder func emptyState() -> some View {
        VStack(spacing: 12) {
            Image(systemName: "shippingbox")
                .font(.system(size: 36))
                .foregroundStyle(.tertiary)
            Text("No items yet")
                .font(.headline)
            Text("We couldn’t find any items to display yet. Pull to refresh to try again.")
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
        }
        .padding(.vertical, 40)
        .frame(maxWidth: .infinity)
    }
    
    var loadingIndicator: some View {
        HStack(spacing: 8) {
            ProgressView()
            Text("Loading")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
    }
}

#Preview {
    @Previewable @State var dependencies = PokemonStorePreviewDependencies()
    
    PokeDexOverlay {
        NavigationStack {
            ItemListScreen()
        }
        .environment(dependencies.pokemonStore)
        .environment(dependencies.itemStore)
    }
    .modelContainer(dependencies.container)
}
