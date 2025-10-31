//
//  PokemonDetailsModel.swift
//  pokedex
//
//  Created by Branimir Gregov on 15.10.2025..
//

import Foundation

struct PokemonDetailsModel: Codable {
    struct Element: Codable, Identifiable {
        struct PokemonType: Codable {
            struct TypeModel: Codable {
                struct TypeName: Codable {
                    let name: String
                }
                
                let typeNames: [TypeName]
                
                enum CodingKeys: String, CodingKey {
                    case typeNames = "typenames"
                }
            }
            
            let typeId: Int
            let type: TypeModel
            
            enum CodingKeys: String, CodingKey {
                case typeId = "type_id"
                case type
            }
        }
        
        struct PokemonSprites: Codable {
            let primary: String?
            let fallback: String?
        }
        
        struct PokemonAbility: Codable {
            struct Ability: Codable {
                struct AbilityName: Codable {
                    let name: String
                }
                
                let abilityNames: [AbilityName]
                
                enum CodingKeys: String, CodingKey {
                    case abilityNames = "abilitynames"
                }
            }
            
            let ability: Ability
        }
        
        struct PokemonStatsAggregate: Codable {
            struct Node: Codable {
                struct Stat: Codable {
                    struct PokemonStatsAggregate: Codable {
                        struct Aggregate: Codable {
                            struct Max: Codable {
                                let baseStat: Int
                                
                                enum CodingKeys: String, CodingKey {
                                    case baseStat = "base_stat"
                                }
                            }
                            
                            let max: Max
                        }
                        
                        let aggregate: Aggregate
                    }
                    
                    struct StatName: Codable {
                        let name: String
                    }
                    
                    let pokemonStatsAggregate: PokemonStatsAggregate
                    let statNames: [StatName]
                    
                    enum CodingKeys: String, CodingKey {
                        case pokemonStatsAggregate = "pokemonstats_aggregate"
                        case statNames = "statnames"
                    }
                }
                
                let baseStat: Int
                let stat: Stat
                
                enum CodingKeys: String, CodingKey {
                    case baseStat = "base_stat"
                    case stat
                }
            }
            
            let nodes: [Node]
        }
        
        struct PokemonSpecy: Codable {
            struct EvolutionChain: Codable {
                struct PokemonSpecies: Codable {
                    struct Pokemon: Codable, Identifiable {
                        let id: Int
                        let name: String
                        let order: Int
                        let sprites: [PokemonSprites]
                        
                        enum CodingKeys: String, CodingKey {
                            case id
                            case name
                            case order
                            case sprites = "pokemonsprites"
                        }
                    }
                    
                    let pokemons: [Pokemon]
                }
                
                let pokemonSpecies: [PokemonSpecies]
                
                enum CodingKeys: String, CodingKey {
                    case pokemonSpecies = "pokemonspecies"
                }
            }
            
            let evolutionChain: EvolutionChain?
            
            enum CodingKeys: String, CodingKey {
                case evolutionChain = "evolutionchain"
            }
        }
        
        let id: Int
        let name: String
        let weight: Int
        let height: Int
        let pokemonTypes: [PokemonType]
        let sprites: [PokemonSprites]
        let abilities: [PokemonAbility]
        let pokemonStatsAggregate: PokemonStatsAggregate
        let pokemonSpecy: PokemonSpecy?
        
        enum CodingKeys: String, CodingKey {
            case id
            case name
            case weight
            case height
            case pokemonTypes = "pokemontypes"
            case sprites = "pokemonsprites"
            case abilities = "pokemonabilities"
            case pokemonStatsAggregate = "pokemonstats_aggregate"
            case pokemonSpecy = "pokemonspecy"
        }
    }
    
    let pokemon: [Element]
}

extension PokemonDetailsModel.Element {
    var imageUrl: URL? {
        guard let string = sprites.first?.primary ?? sprites.first?.fallback else { return nil }
        return URL(string: string)
    }
    
    var evolutionChainPokemon: [PokemonSpecy.EvolutionChain.PokemonSpecies.Pokemon] {
        guard let species = pokemonSpecy?.evolutionChain?.pokemonSpecies else {
            return []
        }
        
        return species
            .flatMap { $0.pokemons }
            .sorted { $0.order < $1.order }
    }
}

extension PokemonDetailsModel.Element.PokemonSpecy.EvolutionChain.PokemonSpecies.Pokemon {
    var imageUrl: URL? {
        guard let sprite = sprites.first,
              let string = sprite.primary ?? sprite.fallback
        else {
            return nil
        }
        
        return URL(string: string)
    }
    
    var displayName: String {
        name.capitalized
    }
    
    var orderText: String {
        String(format: "#%03d", order)
    }
}
