//
//  PreviewHTTPClient.swift
//  pokedex
//
//  Created by Branimir Gregov on 18.10.2025..
//

import Foundation

struct PreviewHTTPClient: HTTPClientProtocol {
    private let primaryImageUrl: String = "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/home/"
    private let fallbackImageUrl: String = "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/"
    
    func getPokemonList(limit: Int, offset: Int) async -> PokemonListModel {
        let allPokemon: [PokemonListModel.Element] = [
            PokemonListModel.Element(
                id: 1,
                name: "bulbasaur",
                pokemonTypes: [PokemonType.grass, .poison].map { PokemonListModel.Element.PokemonType(typeId: $0.rawValue) },
                sprites: [
                    PokemonListModel.Element.PokemonSprites(
                        primary: primaryImageUrl + "1.png",
                        fallback: fallbackImageUrl + "1.png"
                    )
                ]
            ),
            PokemonListModel.Element(
                id: 4,
                name: "charmander",
                pokemonTypes: [PokemonType.fire].map { PokemonListModel.Element.PokemonType(typeId: $0.rawValue) },
                sprites: [
                    PokemonListModel.Element.PokemonSprites(
                        primary: primaryImageUrl + "4.png",
                        fallback: fallbackImageUrl + "4.png"
                    )
                ]
            ),
            PokemonListModel.Element(
                id: 7,
                name: "squirtle",
                pokemonTypes: [PokemonType.water].map { PokemonListModel.Element.PokemonType(typeId: $0.rawValue) },
                sprites: [
                    PokemonListModel.Element.PokemonSprites(
                        primary: primaryImageUrl + "7.png",
                        fallback: fallbackImageUrl + "7.png"
                    )
                ]
            ),
            PokemonListModel.Element(
                id: 25,
                name: "pikachu",
                pokemonTypes: [PokemonType.electric].map { PokemonListModel.Element.PokemonType(typeId: $0.rawValue) },
                sprites: [
                    PokemonListModel.Element.PokemonSprites(
                        primary: primaryImageUrl + "25.png",
                        fallback: fallbackImageUrl + "25.png"
                    )
                ]
            ),
        ]
        let page = Array(allPokemon.dropFirst(offset).prefix(limit))
        return PokemonListModel(pokemon: page)
    }

    func getPokemon(id: Int) async -> PokemonDetailsModel? {
        PokemonDetailsModel.preview
    }
}
