//
//  Pokemon+PreviewData.swift
//  pokedex
//
//  Created by Branimir Gregov on 17.10.2025..
//

import Foundation

extension PokemonDetailsModel {
    static var preview: PokemonDetailsModel {
        PokemonDetailsModel(
            id: 1,
            name: "bulbasaur",
            baseExperience: 64,
            height: 7,
            isDefault: true,
            order: 1,
            weight: 69,
            abilities: [
                PokemonAbility(
                    isHidden: false,
                    slot: 1,
                    ability: NamedAPIResource(name: "overgrow", url: "https://pokeapi.co/api/v2/ability/65/")
                ),
                PokemonAbility(
                    isHidden: true,
                    slot: 3,
                    ability: NamedAPIResource(name: "chlorophyll", url: "https://pokeapi.co/api/v2/ability/34/")
                )
            ],
            forms: [
                NamedAPIResource(name: "bulbasaur", url: "https://pokeapi.co/api/v2/pokemon-form/1/")
            ],
            gameIndices: [
                VersionGameIndex(
                    gameIndex: 1,
                    version: NamedAPIResource(name: "red", url: "https://pokeapi.co/api/v2/version/1/")
                )
            ],
            heldItems: [
                PokemonHeldItem(
                    item: NamedAPIResource(name: "miracle-seed", url: "https://pokeapi.co/api/v2/item/216/"),
                    versionDetails: [
                        PokemonHeldItemVersion(
                            version: NamedAPIResource(name: "red", url: "https://pokeapi.co/api/v2/version/1/"),
                            rarity: 5
                        )
                    ]
                )
            ],
            locationAreaEncounters: "https://pokeapi.co/api/v2/pokemon/1/encounters",
            moves: [
                PokemonMove(
                    move: NamedAPIResource(name: "tackle", url: "https://pokeapi.co/api/v2/move/33/"),
                    versionGroupDetails: [
                        PokemonMoveVersion(
                            moveLearnMethod: NamedAPIResource(name: "level-up", url: "https://pokeapi.co/api/v2/move-learn-method/1/"),
                            versionGroup: NamedAPIResource(name: "red-blue", url: "https://pokeapi.co/api/v2/version-group/1/"),
                            levelLearnedAt: 1,
                            order: 1
                        )
                    ]
                ),
                PokemonMove(
                    move: NamedAPIResource(name: "vine-whip", url: "https://pokeapi.co/api/v2/move/22/"),
                    versionGroupDetails: [
                        PokemonMoveVersion(
                            moveLearnMethod: NamedAPIResource(name: "level-up", url: "https://pokeapi.co/api/v2/move-learn-method/1/"),
                            versionGroup: NamedAPIResource(name: "red-blue", url: "https://pokeapi.co/api/v2/version-group/1/"),
                            levelLearnedAt: 13,
                            order: 2
                        )
                    ]
                )
            ],
            pastTypes: [
                PokemonTypePast(
                    generation: NamedAPIResource(name: "generation-i", url: "https://pokeapi.co/api/v2/generation/1/"),
                    types: [
                        PokemonTypeBla(
                            slot: 1,
                            type: NamedAPIResource(name: "grass", url: "https://pokeapi.co/api/v2/type/12/")
                        ),
                        PokemonTypeBla(
                            slot: 2,
                            type: NamedAPIResource(name: "poison", url: "https://pokeapi.co/api/v2/type/4/")
                        )
                    ]
                )
            ],
            pastAbilities: [],
            sprites: PokemonSprites(
                frontDefault: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/1.png",
                frontShiny: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/shiny/1.png",
                frontFemale: nil,
                frontShinyFemale: nil,
                backDefault: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/back/1.png",
                backShiny: nil,
                backFemale: nil,
                backShinyFemale: nil
            ),
            cries: PokemonCries(
                latest: "https://raw.githubusercontent.com/PokeAPI/cries/master/cries/latest/1.ogg",
                legacy: "https://raw.githubusercontent.com/PokeAPI/cries/master/cries/legacy/1.ogg"
            ),
            species: NamedAPIResource(name: "bulbasaur", url: "https://pokeapi.co/api/v2/pokemon-species/1/"),
            stats: [
                PokemonStat(
                    stat: NamedAPIResource(name: "hp", url: "https://pokeapi.co/api/v2/stat/1/"),
                    effort: 0,
                    baseStat: 45
                ),
                PokemonStat(
                    stat: NamedAPIResource(name: "attack", url: "https://pokeapi.co/api/v2/stat/2/"),
                    effort: 0,
                    baseStat: 49
                ),
                PokemonStat(
                    stat: NamedAPIResource(name: "defense", url: "https://pokeapi.co/api/v2/stat/3/"),
                    effort: 0,
                    baseStat: 49
                ),
                PokemonStat(
                    stat: NamedAPIResource(name: "special-attack", url: "https://pokeapi.co/api/v2/stat/4/"),
                    effort: 1,
                    baseStat: 65
                ),
                PokemonStat(
                    stat: NamedAPIResource(name: "special-defense", url: "https://pokeapi.co/api/v2/stat/5/"),
                    effort: 0,
                    baseStat: 65
                ),
                PokemonStat(
                    stat: NamedAPIResource(name: "speed", url: "https://pokeapi.co/api/v2/stat/6/"),
                    effort: 0,
                    baseStat: 45
                )
            ],
            types: [
                PokemonTypeBla(
                    slot: 1,
                    type: NamedAPIResource(name: "grass", url: "https://pokeapi.co/api/v2/type/12/")
                ),
                PokemonTypeBla(
                    slot: 2,
                    type: NamedAPIResource(name: "poison", url: "https://pokeapi.co/api/v2/type/4/")
                )
            ]
        )
    }
}
