//
//  PokemonScreen.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import SwiftUI

struct PokemonScreen: View {
    private let pokedex = Pokemon.sampleData
    @State private var searchText = ""
    @State private var selectedType: PokemonType?
    
    private var filteredPokemon: [Pokemon] {
        pokedex
            .filter { pokemon in
                guard let selectedType else { return true }
                
                return pokemon.types.contains(selectedType)
            }
            .filter { pokemon in
                searchText.isEmpty ? true : pokemon.matches(searchText: searchText)
            }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    heroSection(visibleCount: filteredPokemon.count, totalCount: pokedex.count)
                    
                    typePicker()
                    
                    pokemonGrid(pokemon: filteredPokemon)
                    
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
    }
}

// MARK: - View builders -
private extension PokemonScreen {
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
    
    @ViewBuilder func typePicker() -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                FilterChip(
                    title: "All",
                    isSelected: selectedType == nil,
                    color: Color(.systemGray3)
                ) {
                    withAnimation(.easeInOut) {
                        selectedType = nil
                    }
                }
                
                ForEach(PokemonType.allCases) { type in
                    FilterChip(
                        title: type.displayName,
                        isSelected: selectedType == type,
                        color: type.color
                    ) {
                        withAnimation(.easeInOut) {
                            selectedType = type
                        }
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }
    
    @ViewBuilder func pokemonGrid(pokemon: [Pokemon]) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 2), spacing: 16) {
            ForEach(pokemon) { entry in
                PokemonCard(pokemon: entry)
            }
        }
    }
}

#Preview {
    PokemonScreen()
}
