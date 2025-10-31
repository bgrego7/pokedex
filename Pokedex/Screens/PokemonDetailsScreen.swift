//
//  PokemonDetailsScreen.swift
//  pokedex
//
//  Created by Branimir Gregov on 17.10.2025..
//

import SwiftData
import SwiftUI

private typealias EvolutionPokemon = PokemonDetails.Evolution

struct PokemonDetailsScreen: View {
    let pokemonId: Int
    @State private var pokemon: PokemonDetails?
    @State private var loadError: PokemonStore.PokemonStoreError?
    
    @Environment(PokemonStore.self) private var pokemonStore: PokemonStore

    var body: some View {
        VStack {
            if let pokemon {
                pokemonDetails(pokemon: pokemon)
            } else if let error = loadError {
                errorState(error: error)
            } else {
                ProgressView()
            }
        }
        .task {
            await loadIfNeeded()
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
        ) { error in
            Button("Close", role: .cancel) {
                loadError = nil
            }
            Button("Retry") {
                Task {
                    await loadIfNeeded(force: true)
                }
            }
        } message: { error in
            Text(error.errorDescription ?? "Please try again later.")
        }
    }
}

// MARK: - View builders -
private extension PokemonDetailsScreen {
    @ViewBuilder func pokemonDetails(pokemon: PokemonDetails) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                header(pokemon: pokemon)
                
                aboutSection(pokemon: pokemon)
                
                if !pokemon.stats.isEmpty {
                    statsSection(pokemon: pokemon)
                }
                
                if !pokemon.evolutions.isEmpty {
                    evolutionSection(pokemon: pokemon)
                }
            }
            .background(
                GeometryReader { proxy in
                    ZStack(alignment: .top) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color(.systemBackground))
                            .frame(width: proxy.size.width, height: proxy.size.height - 115)
                            .offset(y: 115)
                        
                        Image(.pokeball)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 160, height: 160)
                            .foregroundStyle(.ultraThinMaterial.opacity(0.5))
                            .offset(x: 55, y: -55)
                    }
                }
            )
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity)
        }
        .background(pokemon.primaryTypeColor)
        .navigationTitle(pokemon.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(id: "number", placement: .topBarTrailing) {
                Text(pokemon.numberText).padding(.horizontal, 8)
            }
        }
    }
    
    @ViewBuilder func header(pokemon: PokemonDetails) -> some View {
        VStack(spacing: 16) {
            AsyncImage(url: pokemon.imageUrl) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 140, height: 140)
                case .failure:
                    Image(systemName: "questionmark.square.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 140, height: 140)
                        .foregroundStyle(.white.opacity(0.6))
                @unknown default:
                    EmptyView()
                }
            }
            
            if !pokemon.types.isEmpty {
                typeBadges(pokemon: pokemon)
            }
        }
    }
    
    @ViewBuilder func aboutSection(pokemon: PokemonDetails) -> some View {
        HStack {
            Spacer()
            aboutView(icon: .weight, value: pokemon.weightText, name: "Weight")
            Spacer()
            Divider()
            Spacer()
            aboutView(icon: .straighten, value: pokemon.heightText, name: "Height")
            Spacer()
        }
    }
    
    @ViewBuilder func aboutView(icon: ImageResource?, value: String, name: String) -> some View {
        VStack {
            HStack {
                if let icon {
                    Image(icon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
                
                Text(value)
            }
            
            Text(name)
                .font(.caption)
        }
    }

    @ViewBuilder func evolutionSection(pokemon: PokemonDetails) -> some View {
        let evolutions = pokemon.evolutions
        
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(Array(evolutions.enumerated()), id: \.element.id) { index, evolution in
                    NavigationLink(destination: PokemonDetailsScreen(pokemonId: evolution.id)) {
                        evolutionCard(evolution: evolution, isCurrent: evolution.id == pokemon.id)
                    }
                    
                    if index < evolutions.count - 1 {
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .offset(y: -24)
                    }
                }
            }
            .padding(8)
        }
    }
    
    @ViewBuilder func evolutionCard(evolution: EvolutionPokemon, isCurrent: Bool) -> some View {
        VStack(spacing: 8) {
            AsyncImage(url: evolution.imageUrl) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                case .failure:
                    Image(systemName: "questionmark.square.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.white.opacity(0.6))
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 96, height: 96)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isCurrent ? Color.accentColor.opacity(0.15) : Color(.secondarySystemBackground))
            )
            
            Text(evolution.displayName)
                .font(.subheadline.weight(isCurrent ? .bold : .semibold))
                .foregroundStyle(isCurrent ? Color.accentColor : Color.primary)
            
            Text(evolution.orderText)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("evolution-card")
    }

    @ViewBuilder func statsSection(pokemon: PokemonDetails) -> some View {
        PolygonAreaChart(
            elements: pokemon.stats.map {
                .init(name: $0.name, value: $0.value, ratioOfMax: $0.ratioOfMax)
            }
        )
    }

    @ViewBuilder func typeBadges(pokemon: PokemonDetails) -> some View {
        HStack {
            ForEach(pokemon.types) { type in
                Text(type.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(type.color)
                    )
            }
        }
    }

    func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)

            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.secondarySystemBackground))
                .shadow(radius: 5)
        )
    }

    func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
        }
    }
}

private extension PokemonDetailsScreen {
    @MainActor
    func loadIfNeeded(force: Bool = false) async {
        guard force || (pokemon == nil && loadError == nil) else { return }
        
        do {
            pokemon = try await pokemonStore.getPokemon(id: pokemonId)
        } catch let error as PokemonStore.PokemonStoreError {
            loadError = error
        } catch {
            loadError = .unknown(error)
        }
    }
    
    @ViewBuilder
    func errorState(error: PokemonStore.PokemonStoreError) -> some View {
        ContentUnavailableView(
            label: {
                Label("Unable to load Pokémon", systemImage: "exclamationmark.triangle")
            },
            description: {
                Text(error.errorDescription ?? "Please try again later.")
            },
            actions: {
                Button("Retry") {
                    Task {
                        await loadIfNeeded(force: true)
                    }
                }
            }
        )
    }
}

#Preview {
    @Previewable @State var dependencies = PokemonStorePreviewDependencies()
    
    return PokeDexOverlay {
        NavigationStack {
            PokemonDetailsScreen(pokemonId: 1)
        }
        .environment(dependencies.store)
    }
    .modelContainer(dependencies.container)
}
