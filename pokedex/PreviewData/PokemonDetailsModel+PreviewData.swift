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
                    .init(typeId: PokemonType.grass.rawValue, type: .init(typeNames: [.init(name: "Grass")])),
                    .init(typeId: PokemonType.poison.rawValue, type: .init(typeNames: [.init(name: "Poison")])),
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
                pokemonStatsAggregate: PokemonDetailsModel.Element.PokemonStatsAggregate(nodes: [
                    ("HP", 45, 255),
                    ("Attack", 49, 190),
                    ("Defense", 49, 250),
                    ("Special Attack", 65, 216),
                    ("Special Defense", 65, 250),
                    ("Speed", 45, 200),
                ].map { row in
                    PokemonDetailsModel.Element.PokemonStatsAggregate.Node(
                        baseStat: row.1,
                        stat: .init(
                            pokemonStatsAggregate: .init(aggregate: .init(max: .init(baseStat: row.2))),
                            statNames: [.init(name: row.0)]
                        )
                    )
                }),
                pokemonSpecy: .init(
                    evolutionChain: .init(
                        pokemonSpecies: [
                            .init(
                                pokemons: [
                                    .init(
                                        id: 1,
                                        name: "bulbasaur",
                                        order: 1,
                                        sprites: [
                                            .init(
                                                primary: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/home/1.png",
                                                fallback: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/1.png"
                                            )
                                        ]
                                    )
                                ]
                            ),
                            .init(
                                pokemons: [
                                    .init(
                                        id: 2,
                                        name: "ivysaur",
                                        order: 2,
                                        sprites: [
                                            .init(
                                                primary: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/home/2.png",
                                                fallback: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/2.png"
                                            )
                                        ]
                                    )
                                ]
                            ),
                            .init(
                                pokemons: [
                                    .init(
                                        id: 3,
                                        name: "venusaur",
                                        order: 3,
                                        sprites: [
                                            .init(
                                                primary: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/home/3.png",
                                                fallback: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/3.png"
                                            )
                                        ]
                                    )
                                ]
                            )
                        ]
                    )
                )
            )
        ])
    }
}
