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
    @State private var searchResults: [PokemonSummary] = []
    @State private var searchText = ""
    @State private var isSearching = false
    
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

// MARK: - View builders -
private extension PokemonListScreen {
    @ViewBuilder var emptySearchState: some View {
        VStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 32))
                .foregroundStyle(.tertiary)
            
            Text("No Pokémon found")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }
}

// MARK: - Helpers -
private extension PokemonListScreen {
//    var filteredPokemon: [PokemonSummary] {
//        isSearchActive ? searchResults : pokemon
//    }
//    
//    
//    
//    @MainActor
//    func searchIfNeeded() async {
//        searchResults = []
//        
//        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
//        guard !trimmedSearch.isEmpty else {
//            isSearching = false
//            return
//        }
//        
//        isSearching = true
//        defer { isSearching = false }
//        
//        do {
//            let response = try await pokemonStore.searchPokemon(query: trimmedSearch)
//            if Task.isCancelled { return }
//            searchResults = response
//        } catch let error as StoreError {
//            loadError = error
//        } catch {
//            loadError = .unknown(error)
//        }
//    }
//    
//    var isSearchActive: Bool {
//        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
//    }
}

#Preview {
    @Previewable @State var dependencies = PokemonStorePreviewDependencies()
    
    PokeDexOverlay {
        NavigationStack {
            PokemonListScreen()
        }
        .environment(dependencies.pokemonStore)
    }
    .modelContainer(dependencies.container)
}
