//
//  PokemonListScreen.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import SwiftUI

struct PokemonListScreen: View {
    private let pageSize = 24
    
    @State private var pokemon: [PokemonListModel.Element] = []
    @State private var searchResults: [PokemonListModel.Element] = []
    @State private var searchText = ""
    @State private var selectedType: PokemonType?
    @State private var isSearching = false
    @State private var isLoadingPage = false
    @State private var hasMorePages = true
    @State private var nextOffset = 0
    
    @Environment(PokemonStore.self) private var pokemonStore: PokemonStore
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                pokemonGrid(pokemon: filteredPokemon)
                    .padding(8)
                
                if filteredPokemon.isEmpty && isSearchActive && !isSearching {
                    emptySearchState
                }
                
                if isSearching || isLoadingPage {
                    ProgressView()
                        .padding(.vertical, 16)
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search Pokémon or #")
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await loadInitialPageIfNeeded()
        }
        .task(id: searchText) {
            await searchIfNeeded()
        }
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
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2), spacing: 8) {
            ForEach(pokemon) { entry in
                NavigationLink(destination: PokemonDetailsScreen(pokemonId: entry.id)) {
                    PokemonCard(pokemon: entry)
                }
                .onAppear {
                    Task {
                        await loadMoreIfNeeded(for: entry)
                    }
                }
            }
        }
    }
    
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
    var filteredPokemon: [PokemonListModel.Element] {
        isSearchActive ? searchResults : pokemon
    }
    
    @MainActor
    func loadInitialPageIfNeeded() async {
        guard pokemon.isEmpty else { return }
        nextOffset = 0
        hasMorePages = true
        await loadNextPage()
    }
    
    @MainActor
    func loadMoreIfNeeded(for entry: PokemonListModel.Element) async {
        guard !isSearchActive, hasMorePages, !isLoadingPage else { return }
        guard let index = pokemon.firstIndex(where: { $0.id == entry.id }) else { return }
        
        let thresholdIndex = max(pokemon.count - 6, 0)
        guard index >= thresholdIndex else { return }
        
        await loadNextPage()
    }
    
    @MainActor
    func loadNextPage() async {
        guard !isLoadingPage else { return }
        
        isLoadingPage = true
        defer { isLoadingPage = false }
        
        let page = await pokemonStore.getPokemonList(limit: pageSize, offset: nextOffset).pokemon
        
        if page.isEmpty {
            hasMorePages = false
        } else {
            let existingIDs = Set(pokemon.map(\.id))
            let newEntries = page.filter { !existingIDs.contains($0.id) }
            pokemon.append(contentsOf: newEntries)
            nextOffset += page.count
            hasMorePages = page.count == pageSize
        }
    }
    
    @MainActor
    func searchIfNeeded() async {
        searchResults = []
        
        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSearch.isEmpty else {
            isSearching = false
            return
        }
        
        isSearching = true
        defer { isSearching = false }
        
        let response = await pokemonStore.searchPokemon(query: trimmedSearch)
        if Task.isCancelled { return }
        searchResults = response.pokemon
    }
    
    var isSearchActive: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

#Preview {
    @Previewable @State var pokemonStore = PokemonStore(httpClient: PreviewHTTPClient())
    
    PokeDexOverlay {
        NavigationStack {
            PokemonListScreen()
        }
        .environment(pokemonStore)
    }
}
