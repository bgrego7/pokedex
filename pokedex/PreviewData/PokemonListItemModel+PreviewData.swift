//
//  PokemonListItemModel+PreviewData.swift
//  pokedex
//
//  Created by Branimir Gregov on 22.10.2025..
//

import Foundation

extension PokemonListModel.Element {
    static var preview: Self {
        PokemonListModel.Element(
            id: 1,
            name: "bulbasaur",
            species: PokemonSpecy(colorId: PokemonColor.green.rawValue),
            sprites: [
                PokemonSprites(
                    primary: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/home/1.png",
                    fallback: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/1.png"
                )
            ]
        )
    }
}
