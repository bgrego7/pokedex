//
//  PokemonCache.swift
//  pokedex
//
//  Created by Branimir Gregov on 17.10.2025..
//

import Foundation
import SwiftData

@Model
final class CachedPokemonSummary {
    @Attribute(.unique) var id: Int
    var name: String
    var searchableName: String
    var formattedNumber: String
    var searchableNumber: String
    var typeIDs: [Int]
    var imageUrl: String?
    var updatedAt: Date
    
    init(
        id: Int,
        name: String,
        typeIDs: [Int],
        imageUrl: String?,
        updatedAt: Date
    ) {
        self.id = id
        self.name = name
        self.typeIDs = typeIDs
        self.imageUrl = imageUrl
        self.updatedAt = updatedAt
        self.searchableName = name.lowercased()
        let formattedNumber = Self.formatNumber(for: id)
        self.formattedNumber = formattedNumber
        self.searchableNumber = formattedNumber.lowercased()
    }
    
    func update(
        name: String,
        typeIDs: [Int],
        imageUrl: String?,
        timestamp: Date
    ) {
        self.name = name
        self.typeIDs = typeIDs
        self.imageUrl = imageUrl
        self.updatedAt = timestamp
        self.searchableName = name.lowercased()
        self.formattedNumber = Self.formatNumber(for: id)
        self.searchableNumber = formattedNumber.lowercased()
    }
    
    private static func formatNumber(for id: Int) -> String {
        String(format: "#%03d", id)
    }
}

@Model
final class CachedPokemonListPage {
    @Attribute(.unique) var cacheKey: String
    var offset: Int
    var limit: Int
    var pokemonIDs: [Int]
    var updatedAt: Date
    
    init(offset: Int, limit: Int, pokemonIDs: [Int], updatedAt: Date) {
        self.cacheKey = Self.makeKey(offset: offset, limit: limit)
        self.offset = offset
        self.limit = limit
        self.pokemonIDs = pokemonIDs
        self.updatedAt = updatedAt
    }
    
    static func makeKey(offset: Int, limit: Int) -> String {
        "\(offset)-\(limit)"
    }
    
    func update(offset: Int, limit: Int, pokemonIDs: [Int], updatedAt: Date) {
        self.offset = offset
        self.limit = limit
        self.pokemonIDs = pokemonIDs
        self.updatedAt = updatedAt
        self.cacheKey = Self.makeKey(offset: offset, limit: limit)
    }
}

@Model
final class CachedPokemonDetails {
    @Attribute(.unique) var id: Int
    var name: String
    var imageUrl: String?
    var height: Int
    var weight: Int
    @Attribute var types: [CachedPokemonTypeInfo]
    @Attribute var stats: [CachedPokemonStat]
    @Attribute var evolutions: [CachedPokemonEvolution]
    var updatedAt: Date
    
    init(
        id: Int,
        name: String,
        imageUrl: String?,
        height: Int,
        weight: Int,
        types: [CachedPokemonTypeInfo],
        stats: [CachedPokemonStat],
        evolutions: [CachedPokemonEvolution],
        updatedAt: Date
    ) {
        self.id = id
        self.name = name
        self.imageUrl = imageUrl
        self.height = height
        self.weight = weight
        self.types = types
        self.stats = stats
        self.evolutions = evolutions
        self.updatedAt = updatedAt
    }
    
    func update(
        name: String,
        imageUrl: String?,
        height: Int,
        weight: Int,
        types: [CachedPokemonTypeInfo],
        stats: [CachedPokemonStat],
        evolutions: [CachedPokemonEvolution],
        timestamp: Date
    ) {
        self.name = name
        self.imageUrl = imageUrl
        self.height = height
        self.weight = weight
        self.types = types
        self.stats = stats
        self.evolutions = evolutions
        self.updatedAt = timestamp
    }
}

struct CachedPokemonTypeInfo: Codable, Equatable {
    let id: Int
    let name: String
}

struct CachedPokemonStat: Codable, Equatable {
    let id: String
    let name: String
    let value: Int
    let ratioOfMax: Double
}

struct CachedPokemonEvolution: Codable, Equatable {
    let id: Int
    let name: String
    let order: Int
    let imageUrl: String?
}
