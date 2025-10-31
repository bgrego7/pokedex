//
//  PokemonListScreen.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import SwiftData
import SwiftUI

struct PokemonListScreen: View {
    private let pageSize = 24
    
    @State private var pokemon: [PokemonSummary] = []
    @State private var searchResults: [PokemonSummary] = []
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var isLoadingPage = false
    @State private var hasMorePages = true
    @State private var nextOffset = 0
    @State private var loadError: PokemonStore.PokemonStoreError?
    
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
        .alert(
            "Something went wrong",
            isPresented: .init(
                get: { loadError != nil },
                set: { isPresented in
                    if !isPresented {
                        loadError = nil
                    }
                }
            ),
            presenting: loadError
        ) { _ in
            Button("Retry") {
                loadError = nil
                Task {
                    if isSearchActive {
                        await searchIfNeeded()
                    } else {
                        await loadNextPage()
                    }
                }
            }
            Button("Cancel", role: .cancel) {
                loadError = nil
            }
        } message: { error in
            Text(error.errorDescription ?? "Please try again later.")
        }
    }
}

// MARK: - View builders -
private extension PokemonListScreen {
    @ViewBuilder func pokemonGrid(pokemon: [PokemonSummary]) -> some View {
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
    var filteredPokemon: [PokemonSummary] {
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
    func loadMoreIfNeeded(for entry: PokemonSummary) async {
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
        
        do {
            let page = try await pokemonStore.getPokemonList(limit: pageSize, offset: nextOffset)
            
            if page.isEmpty {
                hasMorePages = false
            } else {
                let existingIDs = Set(pokemon.map(\.id))
                let newEntries = page.filter { !existingIDs.contains($0.id) }
                pokemon.append(contentsOf: newEntries)
                nextOffset += page.count
                hasMorePages = page.count == pageSize
            }
        } catch let error as PokemonStore.PokemonStoreError {
            loadError = error
        } catch {
            loadError = .unknown(error)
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
        
        do {
            let response = try await pokemonStore.searchPokemon(query: trimmedSearch)
            if Task.isCancelled { return }
            searchResults = response
        } catch let error as PokemonStore.PokemonStoreError {
            loadError = error
        } catch {
            loadError = .unknown(error)
        }
    }
    
    var isSearchActive: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

#Preview {
    @Previewable @State var dependencies = PokemonStorePreviewDependencies()
    
    return PokeDexOverlay {
        NavigationStack {
            PokemonListScreen()
        }
        .environment(dependencies.store)
    }
    .modelContainer(dependencies.container)
}
