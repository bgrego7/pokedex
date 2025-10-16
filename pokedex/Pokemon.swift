//
//  Pokemon.swift
//  pokedex
//
//  Created by Branimir Gregov on 15.10.2025..
//

import SwiftUI

struct Pokemon: Identifiable {
    let number: Int
    let name: String
    let types: [PokemonType]

    var id: Int { number }

    var numberText: String {
        String(format: "#%03d", number)
    }

    var initials: String {
        String(name.prefix(1))
    }

    func matches(searchText: String) -> Bool {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return true }

        if trimmed.first == "#" {
            let query = trimmed.dropFirst()
            return numberText.contains(query) || String(number).contains(query)
        }

        let normalized = trimmed.lowercased()
        if name.lowercased().contains(normalized) {
            return true
        }

        return types.contains { type in
            type.displayName.lowercased().contains(normalized)
        }
    }

    var accentColors: [Color] {
        let colors = types.map(\.color)
        if colors.isEmpty {
            return [Color(.systemGray4), Color(.systemGray2)]
        }
        if colors.count == 1, let first = colors.first {
            return [first, first.opacity(0.7)]
        }
        return colors
    }
}

enum PokemonType: String, CaseIterable, Identifiable {
    case grass
    case poison
    case fire
    case water
    case electric
    case bug
    case flying
    case normal
    case fairy
    case rock
    case ground

    var id: String { rawValue }

    var displayName: String {
        rawValue.capitalized
    }

    var color: Color {
        switch self {
        case .grass:
            return Color(red: 0.35, green: 0.62, blue: 0.38)
        case .poison:
            return Color(red: 0.61, green: 0.25, blue: 0.66)
        case .fire:
            return Color(red: 0.95, green: 0.44, blue: 0.23)
        case .water:
            return Color(red: 0.27, green: 0.52, blue: 0.83)
        case .electric:
            return Color(red: 0.99, green: 0.82, blue: 0.21)
        case .bug:
            return Color(red: 0.56, green: 0.69, blue: 0.24)
        case .flying:
            return Color(red: 0.59, green: 0.69, blue: 0.96)
        case .normal:
            return Color(red: 0.66, green: 0.65, blue: 0.54)
        case .fairy:
            return Color(red: 0.93, green: 0.63, blue: 0.92)
        case .rock:
            return Color(red: 0.69, green: 0.58, blue: 0.34)
        case .ground:
            return Color(red: 0.82, green: 0.71, blue: 0.38)
        }
    }
}

extension Pokemon {
    static let sampleData: [Pokemon] = [
        Pokemon(number: 1, name: "Bulbasaur", types: [.grass, .poison]),
        Pokemon(number: 4, name: "Charmander", types: [.fire]),
        Pokemon(number: 7, name: "Squirtle", types: [.water]),
        Pokemon(number: 10, name: "Caterpie", types: [.bug]),
        Pokemon(number: 12, name: "Butterfree", types: [.bug, .flying]),
        Pokemon(number: 16, name: "Pidgey", types: [.normal, .flying]),
        Pokemon(number: 19, name: "Rattata", types: [.normal]),
        Pokemon(number: 25, name: "Pikachu", types: [.electric]),
        Pokemon(number: 35, name: "Clefairy", types: [.fairy]),
        Pokemon(number: 74, name: "Geodude", types: [.rock, .ground])
    ]
}
