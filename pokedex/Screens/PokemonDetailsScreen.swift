//
//  PokemonDetailsScreen.swift
//  pokedex
//
//  Created by Branimir Gregov on 17.10.2025..
//

import Foundation
import SwiftUI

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
            VStack(spacing: 24) {
                header(pokemon: pokemon)
                
                aboutSection(pokemon: pokemon)
                
                if !pokemon.pokemonStatsAggregate.nodes.isEmpty {
                    statsSection(pokemon: pokemon)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(pokemon.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(id: "bla", placement: .topBarTrailing) {
                Text(pokemon.numberText).padding(.horizontal, 8)
            }
        }
    }
    
    @ViewBuilder func header(pokemon: PokemonDetailsModel.Element) -> some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(.thinMaterial)
                    .frame(width: 160, height: 160)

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
                            .frame(width: 96, height: 96)
                            .foregroundStyle(.white.opacity(0.6))
                    @unknown default:
                        EmptyView()
                    }
                }
            }
            .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 6)

            VStack(spacing: 8) {
                Text(pokemon.displayName)
                    .font(.title.bold())

                Text(pokemon.numberText)
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }

//            if !pokemon.pokemonTypes.isEmpty {
//                typeBadges(pokemon: pokemon)
//            }
        }
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(
                    pokemon.pokemonTypes.first.flatMap { PokemonType(rawValue: $0.typeId) }?.color ?? .gray
                )
        )
        .foregroundStyle(.white)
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

//    @ViewBuilder func abilitiesSection(pokemon: PokemonDetailsModel.Element) -> some View {
//        sectionCard(title: "Abilities") {
//            VStack(alignment: .leading, spacing: 8) {
//                ForEach(pokemon.abilities.sorted { $0.slot < $1.slot }, id: \.ability.name) { ability in
//                    HStack {
//                        Text(ability.ability.name.replacingOccurrences(of: "-", with: " ").capitalized)
//                            .font(.subheadline.weight(.semibold))
//
//                        if ability.isHidden {
//                            Text("Hidden")
//                                .font(.caption2.weight(.semibold))
//                                .padding(.horizontal, 8)
//                                .padding(.vertical, 4)
//                                .background(Capsule().fill(Color(.systemGray5)))
//                        }
//
//                        Spacer()
//                        Text("#\(ability.slot)")
//                            .font(.caption)
//                            .foregroundStyle(.secondary)
//                    }
//                }
//            }
//        }
//    }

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

//    @ViewBuilder func typeBadges(pokemon: PokemonDetailsModel.Element) -> some View {
//        HStack {
//            ForEach(pokemon.types, id: \.type.name) { type in
//                Text(type.type.name.capitalized)
//                    .font(.caption.weight(.semibold))
//                    .padding(.horizontal, 12)
//                    .padding(.vertical, 6)
//                    .background(
//                        Capsule()
//                            .fill(Color.white.opacity(0.18))
//                    )
//                    .overlay(
//                        Capsule()
//                            .stroke(Color.white.opacity(0.35))
//                    )
//            }
//        }
//    }

    func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)

            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24)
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
                .environment(pokemonStore)
        }
    }
}
