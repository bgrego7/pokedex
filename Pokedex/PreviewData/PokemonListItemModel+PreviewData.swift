//
//  PokemonListItemModel+PreviewData.swift
//  pokedex
//
//  Created by Branimir Gregov on 22.10.2025..
//

import Foundation

private typealias GlobalPokemonType = PokemonType

extension PokemonListResponse.Element {
    static var preview: Self {
        PokemonListResponse.Element(
            id: 1,
            name: "bulbasaur",
            pokemonTypes: [GlobalPokemonType.grass, .poison].map { PokemonListResponse.Element.PokemonType(typeId: $0.rawValue) },
            sprites: [
                PokemonSprites(
                    primary: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/home/1.png",
                    fallback: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/1.png"
                )
            ]
        )
    }
}

extension PokemonSummary {
    static var preview: Self {
        PokemonSummary(dto: .preview)
    }
}
