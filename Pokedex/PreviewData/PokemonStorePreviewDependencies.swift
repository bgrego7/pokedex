//
//  PokemonStorePreviewDependencies.swift
//  pokedex
//
//  Created by Branimir Gregov on 17.10.2025..
//

import SwiftData

struct PokemonStorePreviewDependencies {
    let container: ModelContainer
    let store: PokemonStore
    
    init() {
        let container = PokemonCache.makeContainer(isStoredInMemoryOnly: true)
        let context = ModelContext(container)
        self.container = container
        self.store = PokemonStore(
            httpClient: PreviewHTTPClient(),
            modelContext: context
        )
    }
}
