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

#Preview {
    @Previewable @State var dependencies = StorePreviewDependencies()
    
    PokeDexOverlay {
        NavigationStack {
            ItemListScreen()
        }
        .environment(dependencies.pokemonStore)
        .environment(dependencies.itemStore)
    }
    .modelContainer(dependencies.container)
}
