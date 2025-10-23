//
//  PokemonDetailsModel.swift
//  pokedex
//
//  Created by Branimir Gregov on 15.10.2025..
//

import Foundation

struct PokemonDetailsModel: Identifiable, Codable {
    let id: Int
    let name: String
    let baseExperience: Int
    let height: Int
    let isDefault: Bool
    let order: Int
    let weight: Int
    let abilities: [PokemonAbility]
    let forms: [NamedAPIResource]
    let gameIndices: [VersionGameIndex]
    let heldItems: [PokemonHeldItem]
    let locationAreaEncounters: String
    let moves: [PokemonMove]
    let pastTypes: [PokemonTypePast]
    let pastAbilities: [PokemonAbilityPast]
    let sprites: PokemonSprites
    let cries: PokemonCries
    let species: NamedAPIResource
    let stats: [PokemonStat]
    let types: [PokemonTypeBla]
}

struct PokemonAbility: Codable {
    let isHidden: Bool
    let slot: Int
    let ability: NamedAPIResource
}

struct PokemonTypeBla: Codable {
    let slot: Int
    let type: NamedAPIResource
}

struct PokemonFormType: Codable {
    let slot: Int
    let type: NamedAPIResource
}

struct PokemonTypePast: Codable {
    let generation: NamedAPIResource
    let types: [PokemonTypeBla]
}

struct PokemonAbilityPast: Codable {
    let generation: NamedAPIResource
    let abilities: [PokemonAbility]
}

struct PokemonHeldItem: Codable {
    let item: NamedAPIResource
    let versionDetails: [PokemonHeldItemVersion]
}

struct PokemonHeldItemVersion: Codable {
    let version: NamedAPIResource
    let rarity: Int
}

struct PokemonMove: Codable {
    let move: NamedAPIResource
    let versionGroupDetails: [PokemonMoveVersion]
}

struct PokemonMoveVersion: Codable {
    let moveLearnMethod: NamedAPIResource
    let versionGroup: NamedAPIResource
    let levelLearnedAt: Int
    let order: Int
}

struct PokemonStat: Codable {
    let stat: NamedAPIResource
    let effort: Int
    let baseStat: Int
}

struct PokemonSprites: Codable {
    let frontDefault: String?
    let frontShiny: String?
    let frontFemale: String?
    let frontShinyFemale: String?
    let backDefault: String?
    let backShiny: String?
    let backFemale: String?
    let backShinyFemale: String?
}

struct PokemonCries: Codable {
    let latest: String?
    let legacy: String?
}


