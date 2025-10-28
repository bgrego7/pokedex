//
//  PokemonDetailsModel+PreviewData.swift
//  pokedex
//
//  Created by Branimir Gregov on 17.10.2025..
//

import Foundation

extension PokemonDetailsModel {
    static var preview: PokemonDetailsModel {
        PokemonDetailsModel(pokemon: [
            PokemonDetailsModel.Element(
                id: 1,
                name: "bulbasaur",
                weight: 69,
                height: 7,
                pokemonTypes: [
                    .init(typeId: PokemonType.grass.rawValue),
                    .init(typeId: PokemonType.poison.rawValue),
                ],
                sprites: [
                    .init(
                        primary: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/home/1.png",
                        fallback: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/1.png"
                    )
                ],
                abilities: ["Overgrow, Chlorophyll"].map {
                    .init(
                        ability: .init(
                            abilityNames: [.init(name: $0)]
                        )
                    )
                },
                stats: [
                    ("HP", 45),
                    ("Attack", 49),
                    ("Defense", 49),
                    ("Special Attack", 65),
                    ("Special Defense", 65),
                    ("Speed", 45),
                ].map {
                    .init(
                        baseStat: $0.1,
                        stat: .init(statNames: [.init(name: $0.0)])
                    )
                }
            )
        ])
    }
}
