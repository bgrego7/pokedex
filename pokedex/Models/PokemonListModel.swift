//
//  PokemonListModel.swift
//  pokedex
//
//  Created by Branimir Gregov on 22.10.2025..
//

import Foundation
import SwiftUI

struct PokemonListModel: Codable {
    struct Element: Codable, Identifiable {
        struct PokemonSpecy: Codable {
            let colorId: Int
            
            enum CodingKeys: String, CodingKey {
                case colorId = "pokemon_color_id"
            }
        }
        
        struct PokemonSprites: Codable {
            let primary: String?
            let fallback: String
        }
        
        let id: Int
        let name: String
        let species: PokemonSpecy
        let sprites: [PokemonSprites]
        
        enum CodingKeys: String, CodingKey {
            case id
            case name
            case species = "pokemonspecy"
            case sprites = "pokemonsprites"
        }
    }
    
    let pokemon: [Element]
}



extension PokemonListModel.Element {
    var imageUrl: URL {
        let string = sprites.first?.primary ?? sprites.first!.fallback
        return URL(string: string)!
    }
    
    var numberText: String {
        String(format: "#%03d", id)
    }
    
    var cardColor: Color {
        return if let color = PokemonColor(rawValue: species.colorId) {
            color.color
        } else {
            .gray
        }
    }
}
