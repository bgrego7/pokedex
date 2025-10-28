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
            let typeId: Int
            
            enum CodingKeys: String, CodingKey {
                case typeId = "type_id"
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
        
        struct PokemonStats: Codable {
            struct Stat: Codable {
                struct StatName: Codable {
                    let name: String
                }
                
                let statNames: [StatName]
                
                enum CodingKeys: String, CodingKey {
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
        
        let id: Int
        let name: String
        let weight: Int
        let height: Int
        let pokemonTypes: [PokemonType]
        let sprites: [PokemonSprites]
        let abilities: [PokemonAbility]
        let stats: [PokemonStats]
        
        enum CodingKeys: String, CodingKey {
            case id
            case name
            case weight
            case height
            case pokemonTypes = "pokemontypes"
            case sprites = "pokemonsprites"
            case abilities = "pokemonabilities"
            case stats = "pokemonstats"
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
