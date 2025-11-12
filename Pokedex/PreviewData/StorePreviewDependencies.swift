//
//  StorePreviewDependencies.swift
//  Pokedex
//
//  Created by Branimir Gregov on 17.10.2025..
//

import SwiftData

struct StorePreviewDependencies {
    let container: ModelContainer
    let pokemonStore: PokemonStore
    let itemStore: ItemStore
    
    init() {
        let container = PersistenceContainer.makeContainer(isStoredInMemoryOnly: true)
        let context = ModelContext(container)
        let httpClient = PreviewHTTPClient()
        self.container = container
        self.pokemonStore = PokemonStore(
            httpClient: httpClient,
            modelContext: context
        )
        self.itemStore = ItemStore(
            httpClient: httpClient,
            modelContext: context
        )
    }
}
