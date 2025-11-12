//
//  PokemonDetails.swift
//  pokedex
//
//  Created by Branimir Gregov on 30.10.2025..
//

import Foundation
import SwiftUI

struct PokemonDetails: Identifiable, Equatable {
    struct TypeInfo: Identifiable, Equatable {
        let id: Int
        let name: String
        let color: Color
        
        var displayName: String {
            name.capitalized
        }
    }
    
    struct Stat: Identifiable, Equatable {
        let id: String
        let name: String
        let value: Int
        let ratioOfMax: Double
    }
    
    struct Evolution: Identifiable, Equatable {
        let id: Int
        let name: String
        let order: Int
        let imageUrl: URL?
        
        var displayName: String {
            name.capitalized
        }
        
        var orderText: String {
            String(format: "#%03d", order)
        }
    }
    
    let id: Int
    let name: String
    let imageUrl: URL?
    let weightText: String
    let heightText: String
    let types: [TypeInfo]
    let stats: [Stat]
    let evolutions: [Evolution]
    
    var displayName: String {
        name.capitalized
    }
    
    var numberText: String {
        String(format: "#%03d", id)
    }
    
    var primaryTypeColor: Color {
        types.first?.color ?? .gray
    }
}

extension PokemonDetails {
    init?(dto: PokemonDetailsResponse.Element) {
        let heightMeters = Double(dto.height) / 10
        let weightKilograms = Double(dto.weight) / 10
        
        let mappedTypes: [TypeInfo] = dto.pokemonTypes.compactMap { type in
            guard let pokemonType = PokemonType(rawValue: type.typeId) else {
                return nil
            }
            
            let localizedName = type.type.typeNames.first?.name ?? pokemonType.displayName
            
            return TypeInfo(
                id: type.typeId,
                name: localizedName,
                color: pokemonType.color
            )
        }
        
        let mappedStats: [Stat] = dto.pokemonStatsAggregate.nodes.compactMap { node in
            guard let statName = node.stat.statNames.first?.name else {
                return nil
            }
            
            let normalizedName = statName
                .replacingOccurrences(of: "Special Defense", with: "Sp. Def")
                .replacingOccurrences(of: "Special Attack", with: "Sp. Att")
            
            let maxValue = node.stat.pokemonStatsAggregate.aggregate.max.baseStat
            let ratio = maxValue == 0 ? 0 : Double(node.baseStat) / Double(maxValue)
            
            return Stat(
                id: normalizedName,
                name: normalizedName,
                value: node.baseStat,
                ratioOfMax: ratio
            )
        }
        
        let evolutionPokemon = dto.evolutionChainPokemon.map {
            Evolution(
                id: $0.id,
                name: $0.name,
                order: $0.order,
                imageUrl: $0.imageUrl
            )
        }
        
        self.init(
            id: dto.id,
            name: dto.name,
            imageUrl: dto.imageUrl,
            weightText: String(format: "%.1f kg", weightKilograms),
            heightText: String(format: "%.1f m", heightMeters),
            types: mappedTypes,
            stats: mappedStats,
            evolutions: evolutionPokemon
        )
    }
}
