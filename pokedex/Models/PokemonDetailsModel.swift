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
            struct ´Type´: Codable {
                struct TypeName: Codable {
                    let name: String
                }
                
                let typeNames: [TypeName]
                
                enum CodingKeys: String, CodingKey {
                    case typeNames = "typenames"
                }
            }
            
            let typeId: Int
            let type: ´Type´
            
            enum CodingKeys: String, CodingKey {
                case typeId = "type_id"
                case type
            }
        }
        
        struct PokemonSprites: Codable {
            let primary: String?
            let fallback: String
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
        
        let id: Int
        let name: String
        let weight: Int
        let height: Int
        let pokemonTypes: [PokemonType]
        let sprites: [PokemonSprites]
        let abilities: [PokemonAbility]
        let pokemonStatsAggregate: PokemonStatsAggregate
        
        enum CodingKeys: String, CodingKey {
            case id
            case name
            case weight
            case height
            case pokemonTypes = "pokemontypes"
            case sprites = "pokemonsprites"
            case abilities = "pokemonabilities"
            case pokemonStatsAggregate = "pokemonstats_aggregate"
        }
    }
    
    let pokemon: [Element]
}

extension PokemonDetailsModel.Element {
    var imageUrl: URL {
        let string = sprites.first!.primary ?? sprites.first!.fallback
        return URL(string: string)!
    }
}
