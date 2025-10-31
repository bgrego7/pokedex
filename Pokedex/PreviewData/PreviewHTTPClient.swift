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
    
    func getPokemonList(limit: Int, offset: Int) async throws -> PokemonListModel {
        let page = Array(allPokemon.dropFirst(offset).prefix(limit))
        return PokemonListModel(pokemon: page)
    }

    func searchPokemon(query: String) async throws -> PokemonListModel {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else { return PokemonListModel(pokemon: []) }
        
        let normalizedQuery = trimmedQuery.lowercased()
        let results = allPokemon.filter { entry in
            entry.name.lowercased().contains(normalizedQuery) ||
            entry.numberText.lowercased().contains(normalizedQuery)
        }
        
        return PokemonListModel(pokemon: results)
    }

    func getPokemon(id: Int) async throws -> PokemonDetailsModel? {
        PokemonDetailsModel.preview
    }

    private var allPokemon: [PokemonListModel.Element] {
        let highlighted: [Int: PokemonListModel.Element] = [
            1: PokemonListModel.Element(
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
            4: PokemonListModel.Element(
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
            7: PokemonListModel.Element(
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
            25: PokemonListModel.Element(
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
        
        return (1...60).map { id in
            if let preset = highlighted[id] {
                return preset
            }
            
            let fallbackType = PokemonType(rawValue: ((id - 1) % 18) + 1) ?? .normal
            
            return PokemonListModel.Element(
                id: id,
                name: "preview-\(id)",
                pokemonTypes: [
                    .init(typeId: fallbackType.rawValue)
                ],
                sprites: [
                    .init(
                        primary: primaryImageUrl + "\(id).png",
                        fallback: fallbackImageUrl + "\(id).png"
                    )
                ]
            )
        }
    }
}
