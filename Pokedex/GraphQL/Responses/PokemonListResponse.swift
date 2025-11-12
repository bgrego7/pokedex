//
//  PokemonListResponse.swift
//  pokedex
//
//  Created by Branimir Gregov on 22.10.2025..
//

import Foundation
import SwiftUI

private typealias GlobalPokemonType = PokemonType

struct PokemonListResponse: Codable {
    struct Element: Codable, Identifiable {
        struct PokemonType: Codable {
            let typeId: Int
            
            enum CodingKeys: String, CodingKey {
                case typeId = "type_id"
            }
        }
        
        struct PokemonSprites: Codable {
            let primary: String?
            let fallback: String?
        }
        
        let id: Int
        let name: String
        let pokemonTypes: [PokemonType]
        let sprites: [PokemonSprites]
        
        enum CodingKeys: String, CodingKey {
            case id
            case name
            case pokemonTypes = "pokemontypes"
            case sprites = "pokemonsprites"
        }
    }
    
    let pokemon: [Element]
}



extension PokemonListResponse.Element {
    var imageUrl: URL? {
        guard let string = sprites.first?.primary ?? sprites.first?.fallback else { return nil }
        return URL(string: string)
    }
    
    var numberText: String {
        String(format: "#%03d", id)
    }
    
    var cardColor: Color {
        return if let typeId = pokemonTypes.first?.typeId,
                  let type = GlobalPokemonType(rawValue: typeId)
        {
            type.color
        } else {
            .gray
        }
    }
}
