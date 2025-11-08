//
//  PokemonStorePreviewDependencies.swift
//  Pokedex
//
//  Created by Branimir Gregov on 17.10.2025..
//

import SwiftData

struct PokemonStorePreviewDependencies {
    let container: ModelContainer
    let pokemonStore: PokemonStore
    let itemStore: ItemStore
    
    init() {
        let container = PersistenceContainer.makeContainer(isStoredInMemoryOnly: true)
        let context = ModelContext(container)
        self.container = container
        self.pokemonStore = PokemonStore(
            httpClient: PreviewHTTPClient(),
            modelContext: context
        )
        self.itemStore = ItemStore(
            httpClient: PreviewHTTPClient(),
            modelContext: context
        )
    }
}
