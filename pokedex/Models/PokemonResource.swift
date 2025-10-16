//
//  PokemonResource.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import Foundation

struct PokemonResource: Identifiable, Codable {
    let id: Int
    let name: String
    
    init(id: Int, name: String) {
        self.id = id
        self.name = name
    }
    
    init(resource: NamedAPIResource) {
        name = resource.name
        id = Int(resource.url.split(separator: "/").last!)!
    }
    
    var imageUrl: URL {
        URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/\(id).png")!
    }
    
    var numberText: String {
        String(format: "#%03d", id)
    }
}
