//
//  PokemonCache.swift
//  pokedex
//
//  Created by Branimir Gregov on 17.10.2025..
//

import Foundation
import SwiftData

enum PokemonCache {
    static let schema = Schema([
        CachedPokemonSummary.self,
        CachedPokemonListPage.self,
        CachedPokemonDetails.self
    ])
    
    static func makeContainer(isStoredInMemoryOnly: Bool = false) -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: isStoredInMemoryOnly)
        do {
            return try ModelContainer(
                for: schema,
                configurations: [configuration]
            )
        } catch {
            fatalError("Unable to create ModelContainer: \(error)")
        }
    }
}

@Model
final class CachedPokemonSummary {
    @Attribute(.unique) var id: Int
    var payload: Data
    var updatedAt: Date
    
    init(id: Int, payload: Data, updatedAt: Date) {
        self.id = id
        self.payload = payload
        self.updatedAt = updatedAt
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
    var payload: Data
    var updatedAt: Date
    
    init(id: Int, payload: Data, updatedAt: Date) {
        self.id = id
        self.payload = payload
        self.updatedAt = updatedAt
    }
}

extension CachedPokemonListPage {
    static func makeKey(offset: Int, limit: Int) -> String {
        "\(offset)-\(limit)"
    }
}

extension PokemonListModel.Element {
    func encodedPayload() throws -> Data {
        let encoder = JSONEncoder()
        return try encoder.encode(self)
    }
    
    static func decode(from data: Data) throws -> Self {
        let decoder = JSONDecoder()
        return try decoder.decode(Self.self, from: data)
    }
}

extension PokemonDetailsModel.Element {
    func encodedPayload() throws -> Data {
        let encoder = JSONEncoder()
        return try encoder.encode(self)
    }
    
    static func decode(from data: Data) throws -> Self {
        let decoder = JSONDecoder()
        return try decoder.decode(Self.self, from: data)
    }
}
