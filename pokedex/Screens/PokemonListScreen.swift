//
//  PokemonListScreen.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import SwiftUI

struct PokemonListScreen: View {
    @State private var pokemon: [PokemonListModel.Element] = []
    @State private var searchText = ""
    @State private var selectedType: PokemonType?
    
    @Environment(PokemonStore.self) private var pokemonStore: PokemonStore
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    heroSection(visibleCount: pokemon.count, totalCount: pokemon.count)
                    
                    pokemonGrid(pokemon: pokemon)
                    
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Pokédex")
            .searchable(text: $searchText, prompt: "Search Pokémon or #")
            .toolbar {
                if selectedType != nil {
                    Button("Clear Filter") {
                        withAnimation(.easeInOut) {
                            selectedType = nil
                        }
                    }
                }
            }
        }
        .task { pokemon = await pokemonStore.getPokemonList().pokemon }
    }
}

// MARK: - View builders -
private extension PokemonListScreen {
    @ViewBuilder func heroSection(visibleCount: Int, totalCount: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Welcome back, Trainer")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Text("Catch them all")
                .font(.largeTitle.bold())
            
            Text("\(visibleCount) of \(totalCount) Pokémon loaded")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    @ViewBuilder func pokemonGrid(pokemon: [PokemonListModel.Element]) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
            ForEach(pokemon) { entry in
                NavigationLink(destination: PokemonDetailsScreen(pokemonId: entry.id)) {
                    PokemonCard(pokemon: entry)
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var pokemonStore = PokemonStore(httpClient: PreviewHTTPClient())
    
    NavigationStack {
        PokemonListScreen()
            .environment(pokemonStore)
    }
}
