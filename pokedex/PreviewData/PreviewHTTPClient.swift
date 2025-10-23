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
    
    func getPokemonList() async -> PokemonListModel {
        PokemonListModel(pokemon: [
            PokemonListModel.Element(
                id: 1,
                name: "bulbasaur",
                species: PokemonListModel.Element.PokemonSpecy(colorId: PokemonColor.green.rawValue),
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
                species: PokemonListModel.Element.PokemonSpecy(colorId: PokemonColor.red.rawValue),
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
                species: PokemonListModel.Element.PokemonSpecy(colorId: PokemonColor.blue.rawValue),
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
                species: PokemonListModel.Element.PokemonSpecy(colorId: PokemonColor.yellow.rawValue),
                sprites: [
                    PokemonListModel.Element.PokemonSprites(
                        primary: primaryImageUrl + "25.png",
                        fallback: fallbackImageUrl + "25.png"
                    )
                ]
            ),
        ])
    }

    func getPokemon(id: Int) async -> PokemonDetailsModel? {
        PokemonDetailsModel.preview
    }
}

