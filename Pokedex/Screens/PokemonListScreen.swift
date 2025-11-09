//
//  PokemonListScreen.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import SwiftData
import SwiftUI

struct PokemonListScreen: View {
    
    @State private var pokemon: [PokemonSummary] = []
    
    @Environment(PokemonStore.self) private var pokemonStore: PokemonStore
    @Environment(AppRouter.self) private var appRouter: AppRouter
    
    var body: some View {
        PagedGridView(
            items: $pokemon,
            getNextPage: pokemonStore.getPokemonList(limit:offset:)
        ) { pokemon in
            NavigationLink(value: AppRoute.pokemonDetails(id: pokemon.id)) {
                PokemonCard(pokemon: pokemon)
            }
        }
    }
}

#Preview {
    @Previewable @State var dependencies = StorePreviewDependencies()
    
    PokeDexOverlay {
        NavigationStack {
            PokemonListScreen()
        }
        .environment(dependencies.pokemonStore)
    }
    .modelContainer(dependencies.container)
}
