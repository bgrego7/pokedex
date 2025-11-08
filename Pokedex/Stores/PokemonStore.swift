//
//  PokemonStore.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import Foundation
import OSLog
import SwiftData

@MainActor
@Observable
class PokemonStore {
    private enum Constants {
        static let cacheTTL: TimeInterval = 60 * 15
    }
    
    struct CachedListResult {
        let pokemon: [PokemonSummary]
        let isStale: Bool
    }
    
    private let httpClient: any HTTPClientProtocol
    private let logger = Logger(subsystem: "pokedex", category: "PokemonStore")
    private let modelContext: ModelContext
    
    init(httpClient: any HTTPClientProtocol, modelContext: ModelContext) {
        self.httpClient = httpClient
        self.modelContext = modelContext
    }
    
    func getPokemonList(limit: Int, offset: Int) async throws -> [PokemonSummary] {
        if let cached = try fetchCachedList(limit: limit, offset: offset) {
            if cached.isStale {
                scheduleListRefresh(limit: limit, offset: offset)
            }
            return cached.pokemon
        }
        
        do {
            return try await fetchAndCacheList(limit: limit, offset: offset)
        } catch {
            logger.error("Failed to load pokemon list: \(error, privacy: .public)")
            throw StoreError.mapError(error)
        }
    }
    
    func searchPokemon(query: String) async throws -> [PokemonSummary] {
        do {
            let response = try await httpClient.searchPokemon(query: query)
            let summaries = response.pokemon.map(PokemonSummary.init(dto:))
            try cacheSummaries(from: response.pokemon, timestamp: Date())
            if modelContext.hasChanges {
                try modelContext.save()
            }
            return summaries
        } catch {
            logger.error("Failed to search pokemon: \(error, privacy: .public)")
            if let cached = try searchCachedPokemon(query: query), !cached.isEmpty {
                return cached
            }
            throw StoreError.mapError(error)
        }
    }
    
    func getPokemonDetails(id: Int) async throws -> PokemonDetails {
        if let cached = try fetchCachedDetails(id: id) {
            if cached.isStale {
                scheduleDetailsRefresh(id: id)
            }
            return cached.details
        }
        
        do {
            return try await fetchAndCacheDetails(id: id)
        } catch let error as StoreError {
            throw error
        } catch {
            logger.error("Failed to fetch pokemon details: \(error, privacy: .public)")
            throw StoreError.mapError(error)
        }
    }
}

// MARK: - Cache -
private extension PokemonStore {    
    func fetchAndCacheList(limit: Int, offset: Int) async throws -> [PokemonSummary] {
        let response = try await httpClient.getPokemonList(limit: limit, offset: offset)
        let timestamp = Date()
        try cacheListResponse(response, limit: limit, offset: offset, timestamp: timestamp)
        return response.pokemon.map(PokemonSummary.init(dto:))
    }
    
    func fetchAndCacheDetails(id: Int) async throws -> PokemonDetails {
        guard let response = try await httpClient.getPokemonDetails(id: id) else {
            logger.error("Pokemon with id \(id, privacy: .public) not found in response.")
            throw StoreError.notFound
        }
        
        guard let dto = response.pokemon.first else {
            logger.error("Pokemon with id \(id, privacy: .public) not found in payload array.")
            throw StoreError.notFound
        }
        
        guard let details = PokemonDetails(dto: dto) else {
            logger.error("Pokemon detail payload invalid for id \(id, privacy: .public).")
            throw StoreError.decoding(nil)
        }
        
        try cacheDetailsResponse(dto: dto, timestamp: Date())
        return details
    }
    
    func fetchCachedList(limit: Int, offset: Int) throws -> CachedListResult? {
        let key = CachedPokemonListPage.makeKey(offset: offset, limit: limit)
        var descriptor = FetchDescriptor<CachedPokemonListPage>(
            predicate: #Predicate { page in
                page.cacheKey == key
            }
        )
        descriptor.fetchLimit = 1
        
        guard let page = try modelContext.fetch(descriptor).first else {
            return nil
        }
        
        let summaries = try page.pokemonIDs.compactMap { id -> PokemonSummary? in
            guard let cached = try fetchSummaryEntity(id: id) else { return nil }
            return try makeSummary(from: cached)
        }
        
        guard summaries.count == page.pokemonIDs.count else {
            return nil
        }
        
        let isStale = Date().timeIntervalSince(page.updatedAt) > Constants.cacheTTL
        return CachedListResult(pokemon: summaries, isStale: isStale)
    }
    
    func fetchSummaryEntity(id: Int) throws -> CachedPokemonSummary? {
        var descriptor = FetchDescriptor<CachedPokemonSummary>(
            predicate: #Predicate { summary in
                summary.id == id
            }
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }
    
    func fetchListPageEntity(offset: Int, limit: Int) throws -> CachedPokemonListPage? {
        let key = CachedPokemonListPage.makeKey(offset: offset, limit: limit)
        var descriptor = FetchDescriptor<CachedPokemonListPage>(
            predicate: #Predicate { page in
                page.cacheKey == key
            }
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }
    
    func makeSummary(from cached: CachedPokemonSummary) throws -> PokemonSummary {
        let dto = try PokemonListModel.Element.decode(from: cached.payload)
        return PokemonSummary(dto: dto)
    }
    
    func cacheListResponse(
        _ response: PokemonListModel,
        limit: Int,
        offset: Int,
        timestamp: Date
    ) throws {
        try cacheSummaries(from: response.pokemon, timestamp: timestamp)
        
        let identifiers = response.pokemon.map(\.id)
        if let page = try fetchListPageEntity(offset: offset, limit: limit) {
            page.update(offset: offset, limit: limit, pokemonIDs: identifiers, updatedAt: timestamp)
        } else {
            modelContext.insert(
                CachedPokemonListPage(
                    offset: offset,
                    limit: limit,
                    pokemonIDs: identifiers,
                    updatedAt: timestamp
                )
            )
        }
        
        if modelContext.hasChanges {
            try modelContext.save()
        }
    }
    
    func cacheSummaries(from elements: [PokemonListModel.Element], timestamp: Date) throws {
        guard !elements.isEmpty else { return }
        
        for element in elements {
            let payload = try element.encodedPayload()
            if let cached = try fetchSummaryEntity(id: element.id) {
                cached.payload = payload
                cached.updatedAt = timestamp
            } else {
                modelContext.insert(
                    CachedPokemonSummary(
                        id: element.id,
                        payload: payload,
                        updatedAt: timestamp
                    )
                )
            }
        }
    }
    
    func fetchCachedDetails(id: Int) throws -> (details: PokemonDetails, isStale: Bool)? {
        var descriptor = FetchDescriptor<CachedPokemonDetails>(
            predicate: #Predicate { entry in
                entry.id == id
            }
        )
        descriptor.fetchLimit = 1
        
        guard let cached = try modelContext.fetch(descriptor).first else {
            return nil
        }
        
        let dto = try PokemonDetailsModel.Element.decode(from: cached.payload)
        guard let details = PokemonDetails(dto: dto) else {
            modelContext.delete(cached)
            if modelContext.hasChanges {
                try modelContext.save()
            }
            return nil
        }
        
        let isStale = Date().timeIntervalSince(cached.updatedAt) > Constants.cacheTTL
        return (details, isStale)
    }
    
    func cacheDetailsResponse(dto: PokemonDetailsModel.Element, timestamp: Date) throws {
        let payload = try dto.encodedPayload()
        if let cached = try fetchCachedDetailsEntity(id: dto.id) {
            cached.payload = payload
            cached.updatedAt = timestamp
        } else {
            modelContext.insert(
                CachedPokemonDetails(
                    id: dto.id,
                    payload: payload,
                    updatedAt: timestamp
                )
            )
        }
        
        if modelContext.hasChanges {
            try modelContext.save()
        }
    }
    
    func fetchCachedDetailsEntity(id: Int) throws -> CachedPokemonDetails? {
        var descriptor = FetchDescriptor<CachedPokemonDetails>(
            predicate: #Predicate { entry in
                entry.id == id
            }
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }
    
    func searchCachedPokemon(query: String) throws -> [PokemonSummary]? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        
        let descriptor = FetchDescriptor<CachedPokemonSummary>()
        let cachedSummaries = try modelContext.fetch(descriptor)
        guard !cachedSummaries.isEmpty else { return [] }
        
        let normalizedQuery = trimmed.lowercased()
        return try cachedSummaries
            .compactMap { try makeSummary(from: $0) }
            .filter { summary in
                summary.name.lowercased().contains(normalizedQuery) ||
                summary.numberText.lowercased().contains(normalizedQuery)
            }
    }
    
    func scheduleListRefresh(limit: Int, offset: Int) {
        Task { [weak self] in
            guard let self else { return }
            do {
                _ = try await self.fetchAndCacheList(limit: limit, offset: offset)
            } catch {
                self.logger.error("Background refresh of pokemon list failed: \(error, privacy: .public)")
            }
        }
    }
    
    func scheduleDetailsRefresh(id: Int) {
        Task { [weak self] in
            guard let self else { return }
            do {
                _ = try await self.fetchAndCacheDetails(id: id)
            } catch {
                if case StoreError.notFound = error {
                    self.logger.error("Background refresh of pokemon details failed – not found for id \(id, privacy: .public)")
                } else {
                    self.logger.error("Background refresh of pokemon details failed: \(error, privacy: .public)")
                }
            }
        }
    }
}
