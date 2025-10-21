//
//  PreviewHTTPClient.swift
//  pokedex
//
//  Created by Branimir Gregov on 18.10.2025..
//

import Foundation

struct PreviewHTTPClient: HTTPClientProtocol {
    func getPokemon() async -> [PokemonModel] {
        [
            PokemonModel(id: 1, name: "Bulbasaur"),
            PokemonModel(id: 4, name: "charmander"),
            PokemonModel(id: 7, name: "squirtle"),
            PokemonModel(id: 25, name: "pikachu"),
        ]
    }

    func getPokemon(id: Int) async -> PokemonDetailsModel? {
        PokemonDetailsModel.preview
    }
}
