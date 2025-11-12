//
//  PokemonSummary.swift
//  pokedex
//
//  Created by Branimir Gregov on 30.10.2025..
//

import Foundation
import SwiftUI

struct PokemonSummary: Identifiable, Equatable {
    let id: Int
    let name: String
    let types: [PokemonType]
    let imageUrl: URL?
    
    var displayName: String {
        name.capitalized
    }
    
    var numberText: String {
        String(format: "#%03d", id)
    }
    
    var cardColor: Color {
        types.first?.color ?? .gray
    }
}

extension PokemonSummary {
    init(dto: PokemonListResponse.Element) {
        self.id = dto.id
        self.name = dto.name
        self.types = dto.pokemonTypes
            .compactMap { PokemonType(rawValue: $0.typeId) }
        self.imageUrl = dto.imageUrl
    }
}
