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
    @State private var pokemon: PokemonDetailsModel?

    private var spriteURL: URL? {
        pokemon?.sprites.frontDefault.flatMap(URL.init(string:))
    }

    private var gradientColors: [Color] {
        let colors = pokemon?.types.map { typeColor(for: $0.type.name) } ?? []
        if colors.isEmpty {
            return [Color(.systemGray5), Color(.systemGray3)]
        }
        if colors.count == 1, let first = colors.first {
            return [first, first.opacity(0.7)]
        }
        return colors
    }

    var body: some View {
        if let pokemon {
            pokemonDetails(pokemon: pokemon)
        } else {
            ProgressView()
                .onAppear { pokemon = .preview }
        }
    }
}

// MARK: - View builders -
private extension PokemonDetailsScreen {
    @ViewBuilder func pokemonDetails(pokemon: PokemonDetailsModel) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                header(pokemon: pokemon)
                
                aboutSection(pokemon: pokemon)
                
                if !pokemon.abilities.isEmpty {
                    abilitiesSection(pokemon: pokemon)
                }
                
                if !pokemon.stats.isEmpty {
                    statsSection(pokemon: pokemon)
                }
                
                if !pokemon.moves.isEmpty {
                    movesSection(pokemon: pokemon, limit: 8)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(pokemon.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(id: "bla", placement: .topBarTrailing) { Text(pokemon.numberText).padding(.horizontal, 8) } }
    }
    
    @ViewBuilder func header(pokemon: PokemonDetailsModel) -> some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(.thinMaterial)
                    .frame(width: 160, height: 160)

                AsyncImage(url: spriteURL) { phase in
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

            if !pokemon.types.isEmpty {
                typeBadges(pokemon: pokemon)
            }
        }
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(
                    LinearGradient(
                        colors: gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .foregroundStyle(.white)
    }

    @ViewBuilder func aboutSection(pokemon: PokemonDetailsModel) -> some View {
        sectionCard(title: "About") {
            infoRow(title: "Base experience", value: "\(pokemon.baseExperience)")
            infoRow(title: "Height", value: pokemon.heightFormatted)
            infoRow(title: "Weight", value: pokemon.weightFormatted)
            infoRow(title: "Species", value: pokemon.species.name.capitalized)
            infoRow(title: "Encounters", value: pokemon.encounterSourceDescription)
        }
    }

    @ViewBuilder func abilitiesSection(pokemon: PokemonDetailsModel) -> some View {
        sectionCard(title: "Abilities") {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(pokemon.abilities.sorted { $0.slot < $1.slot }, id: \.ability.name) { ability in
                    HStack {
                        Text(ability.ability.name.replacingOccurrences(of: "-", with: " ").capitalized)
                            .font(.subheadline.weight(.semibold))

                        if ability.isHidden {
                            Text("Hidden")
                                .font(.caption2.weight(.semibold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(Color(.systemGray5)))
                        }

                        Spacer()
                        Text("#\(ability.slot)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    @ViewBuilder func statsSection(pokemon: PokemonDetailsModel) -> some View {
        sectionCard(title: "Stats") {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(pokemon.stats, id: \.stat.name) { stat in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(stat.stat.name.replacingOccurrences(of: "-", with: " ").capitalized)
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text("\(stat.baseStat)")
                                .font(.subheadline.weight(.bold))
                        }

                        ProgressView(value: Double(stat.baseStat), total: 200)
                            .tint(.accentColor)

                        if stat.effort > 0 {
                            Text("EV yield: \(stat.effort)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
    }

    func movesSection(pokemon: PokemonDetailsModel, limit: Int) -> some View {
        let highlightedMoves = pokemon.moves.prefix(limit)
        let remainingMoves = max(0, pokemon.moves.count - highlightedMoves.count)

        return sectionCard(title: "Moves") {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array(highlightedMoves), id: \.move.name) { move in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(move.move.name.replacingOccurrences(of: "-", with: " ").capitalized)
                            .font(.subheadline.weight(.semibold))

                        if let detail = move.primaryVersionDetail {
                            Text(detail.summary)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                if remainingMoves > 0 {
                    Text("And \(remainingMoves) more moves…")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder func typeBadges(pokemon: PokemonDetailsModel) -> some View {
        HStack {
            ForEach(pokemon.types, id: \.type.name) { type in
                Text(type.type.name.capitalized)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.18))
                    )
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.35))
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

    func typeColor(for name: String) -> Color {
        switch name.lowercased() {
        case "grass": return Color(red: 0.35, green: 0.62, blue: 0.38)
        case "poison": return Color(red: 0.61, green: 0.25, blue: 0.66)
        case "fire": return Color(red: 0.95, green: 0.44, blue: 0.23)
        case "water": return Color(red: 0.27, green: 0.52, blue: 0.83)
        case "electric": return Color(red: 0.99, green: 0.82, blue: 0.21)
        case "bug": return Color(red: 0.56, green: 0.69, blue: 0.24)
        case "flying": return Color(red: 0.59, green: 0.69, blue: 0.96)
        case "normal": return Color(red: 0.66, green: 0.65, blue: 0.54)
        case "fairy": return Color(red: 0.93, green: 0.63, blue: 0.92)
        case "rock": return Color(red: 0.69, green: 0.58, blue: 0.34)
        case "ground": return Color(red: 0.82, green: 0.71, blue: 0.38)
        case "fighting": return Color(red: 0.77, green: 0.3, blue: 0.25)
        case "psychic": return Color(red: 0.9, green: 0.33, blue: 0.47)
        case "ghost": return Color(red: 0.44, green: 0.35, blue: 0.64)
        case "ice": return Color(red: 0.53, green: 0.8, blue: 0.92)
        case "dragon": return Color(red: 0.44, green: 0.1, blue: 0.91)
        case "dark": return Color(red: 0.39, green: 0.33, blue: 0.28)
        case "steel": return Color(red: 0.72, green: 0.72, blue: 0.82)
        default:
            return Color(.systemGray4)
        }
    }
}

private extension PokemonDetailsModel {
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

    var encounterSourceDescription: String {
        guard
            let url = URL(string: locationAreaEncounters),
            let host = url.host
        else {
            return locationAreaEncounters
        }
        return host
    }
}

private extension PokemonMove {
    var primaryVersionDetail: PokemonMoveVersion? {
        versionGroupDetails.sorted { $0.order < $1.order }.first
    }
}

private extension PokemonMoveVersion {
    var summary: String {
        var elements: [String] = []
        if levelLearnedAt > 0 {
            elements.append("Learns at level \(levelLearnedAt)")
        }
        elements.append(moveLearnMethod.name.replacingOccurrences(of: "-", with: " ").capitalized)
        elements.append(versionGroup.name.replacingOccurrences(of: "-", with: " ").capitalized)
        return elements.joined(separator: " • ")
    }
}

#Preview {
    NavigationStack {
        PokemonDetailsScreen(pokemonId: 1)
    }
}
