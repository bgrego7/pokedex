//
//  PokemonDetailsScreen.swift
//  pokedex
//
//  Created by Branimir Gregov on 17.10.2025..
//

import SwiftUI

private typealias EvolutionPokemon = PokemonDetailsModel.Element.PokemonSpecy.EvolutionChain.PokemonSpecies.Pokemon

struct PokemonDetailsScreen: View {
    let pokemonId: Int
    @State private var pokemon: PokemonDetailsModel.Element?
    
    @Environment(PokemonStore.self) private var pokemonStore: PokemonStore

    var body: some View {
        if let pokemon {
            pokemonDetails(pokemon: pokemon)
        } else {
            ProgressView()
                .task { pokemon = await pokemonStore.getPokemon(id: pokemonId)?.pokemon.first }
        }
    }
}

// MARK: - View builders -
private extension PokemonDetailsScreen {
    @ViewBuilder func pokemonDetails(pokemon: PokemonDetailsModel.Element) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                header(pokemon: pokemon)
                
                aboutSection(pokemon: pokemon)
                
                if !pokemon.pokemonStatsAggregate.nodes.isEmpty {
                    statsSection(pokemon: pokemon)
                }
                
                if !pokemon.evolutionChainPokemon.isEmpty {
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
        .background(pokemon.pokemonTypes.first.flatMap { PokemonType(rawValue: $0.typeId) }?.color ?? .gray)
        .navigationTitle(pokemon.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(id: "number", placement: .topBarTrailing) {
                Text(pokemon.numberText).padding(.horizontal, 8)
            }
        }
    }
    
    @ViewBuilder func header(pokemon: PokemonDetailsModel.Element) -> some View {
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
            
            if !pokemon.pokemonTypes.isEmpty {
                typeBadges(pokemon: pokemon)
            }
        }
    }
    
    @ViewBuilder func aboutSection(pokemon: PokemonDetailsModel.Element) -> some View {
        HStack {
            Spacer()
            aboutView(icon: .weight, value: pokemon.weightFormatted, name: "Weight")
            Spacer()
            Divider()
            Spacer()
            aboutView(icon: .straighten, value: pokemon.heightFormatted, name: "Height")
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

    @ViewBuilder func evolutionSection(pokemon: PokemonDetailsModel.Element) -> some View {
        let evolutions = pokemon.evolutionChainPokemon
        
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

    @ViewBuilder func statsSection(pokemon: PokemonDetailsModel.Element) -> some View {
        PolygonAreaChart(
            elements: pokemon.pokemonStatsAggregate.nodes.map {
                .init(
                    name: $0.stat.statNames.first?.name
                        .replacingOccurrences(of: "Special Defense", with: "Sp. Def")
                        .replacingOccurrences(of: "Special Attack", with: "Sp. Att")
                        ?? "-",
                    value: $0.baseStat,
                    ratioOfMax: Double($0.baseStat) / Double($0.stat.pokemonStatsAggregate.aggregate.max.baseStat)
                )
        })
    }

    @ViewBuilder func typeBadges(pokemon: PokemonDetailsModel.Element) -> some View {
        HStack {
            ForEach(pokemon.pokemonTypes, id: \.typeId) { type in
                Text(type.type.typeNames.first?.name.capitalized ?? "-")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(PokemonType(rawValue: type.typeId)?.color ?? .gray)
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

private extension PokemonDetailsModel.Element {
    var displayName: String {
        name.capitalized
    }

    var numberText: String {
        String(format: "#%03d", id)
    }

    var heightFormatted: String {
        let meters = Double(height) / 10
        return String(format: "%.1f m", meters)
    }

    var weightFormatted: String {
        let kilograms = Double(weight) / 10
        return String(format: "%.1f kg", kilograms)
    }
}

#Preview {
    @Previewable @State var pokemonStore = PokemonStore(httpClient: PreviewHTTPClient())
    
    PokeDexOverlay {
        NavigationStack {
            PokemonDetailsScreen(pokemonId: 1)
        }
        .environment(pokemonStore)
    }
}
