//
//  SearchScreen.swift
//  Pokedex
//
//  Created by Branimir Gregov on 09.11.2025..
//

import SwiftUI
import SwiftData

struct SearchScreen: View {
    @State private var pokemon: [PokemonSummary] = []
    @State private var items: [ItemSummary] = []
    @State private var searchText: String = ""
    @State private var isSearching = false
    @State private var loadError: StoreError?
    @Environment(PokemonStore.self) private var pokemonStore: PokemonStore
    @Environment(ItemStore.self) private var itemStore: ItemStore
    
    var body: some View {
        VStack(spacing: 0) {
            if pokemon.isEmpty && items.isEmpty {
                emptySearchState()
            } else {
                grid()
            }
        }
        .overlay {
            if isSearching {
                ProgressView()
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(.regularMaterial)
                    )
            }
        }
        .searchable(text: $searchText)
        .task(id: searchText) {
            //debounce
            try? await Task.sleep(for: .seconds(0.5))
            if Task.isCancelled { return }
            
            await search(query: searchText)
        }
        .toolbarVisibility(.hidden, for: .navigationBar)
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
                    await search(query: searchText)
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
private extension SearchScreen {
    @ViewBuilder func grid() -> some View {
        ScrollView {
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2),
                spacing: 8,
                pinnedViews: [.sectionHeaders]
            ) {
                if !pokemon.isEmpty {
                    Section(header: sectionHeader("Pokémon")) {
                        ForEach(pokemon, id: \.gridId) { pokemon in
                            NavigationLink(value: AppRoute.pokemonDetails(id: pokemon.id)) {
                                PokemonCard(pokemon: pokemon)
                            }
                        }
                    }
                }
                
                if !items.isEmpty {
                    Section(header: sectionHeader("Items")) {
                        ForEach(items, id: \.gridId) { item in
                            NavigationLink(value: AppRoute.itemDetails(id: item.id)) {
                                ItemCard(item: item)
                                    .padding(4)
                            }
                        }
                    }
                    .padding(4)
                }
            }
            .padding([.horizontal, .bottom], 8)
        }
    }
    
    @ViewBuilder func sectionHeader(_ title: String) -> some View {
        let color = Color(.systemBackground)
        Text(title)
            .font(.headline)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(colors: [color, color.opacity(0.6), color.opacity(0)], startPoint: .top, endPoint: .bottom)
            )
    }
    
    @ViewBuilder func emptySearchState() -> some View {
        VStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 32))
                .foregroundStyle(.tertiary)
            
            Text(
                searchText.isEmpty
                ? "Search by name, #, type or category"
                : "No Pokémon or items found"
            )
            .font(.headline)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(8)
    }
}

// MARK: - Helpers -
private extension SearchScreen {
    @MainActor
    func search(query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            resetSearchResults()
            return
        }
        
        guard !Task.isCancelled else { return }
        loadError = nil
        isSearching = true
        defer {
            if !Task.isCancelled {
                isSearching = false
            }
        }
        
        do {
            async let pokemonResults = pokemonStore.searchPokemon(query: trimmed)
            async let itemResults = itemStore.searchItems(query: trimmed)
            let (pokemon, items) = try await (pokemonResults, itemResults)
            guard !Task.isCancelled else { return }
            self.pokemon = pokemon
            self.items = items
        } catch let error as StoreError {
            loadError = error
        } catch {
            loadError = .unknown(error)
        }
    }
    
    @MainActor
    func resetSearchResults() {
        pokemon = []
        items = []
        loadError = nil
        isSearching = false
    }
}

private extension PokemonSummary {
    var gridId: String { "pokemon_\(id)" }
}

private extension ItemSummary {
    var gridId: String { "item_\(id)" }
}

#Preview {
    @Previewable @State var dependencies = StorePreviewDependencies()
    
    PokeDexOverlay {
        NavigationStack {
            SearchScreen()
        }
        .environment(dependencies.pokemonStore)
        .environment(dependencies.itemStore)
    }
    .modelContainer(dependencies.container)
}
