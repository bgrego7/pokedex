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
    
    private var httpClient: any HTTPClientProtocol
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
            throw mapError(error)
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
            throw mapError(error)
        }
    }
    
    func getPokemon(id: Int) async throws -> PokemonDetails {
        if let cached = try fetchCachedDetails(id: id) {
            if cached.isStale {
                scheduleDetailsRefresh(id: id)
            }
            return cached.details
        }
        
        do {
            return try await fetchAndCacheDetails(id: id)
        } catch let error as PokemonStoreError {
            throw error
        } catch {
            logger.error("Failed to fetch pokemon details: \(error, privacy: .public)")
            throw mapError(error)
        }
    }
}

extension PokemonStore {
    enum PokemonStoreError: LocalizedError, Identifiable {
        case connectivity(URLError)
        case configuration(String)
        case graphQL(messages: [String])
        case decoding(DecodingError?)
        case notFound
        case unknown(any Error)
        
        var id: String {
            switch self {
            case .connectivity(let error):
                return "connectivity-\(error.code.rawValue)"
            case .configuration(let message):
                return "configuration-\(message)"
            case .graphQL(let messages):
                return "graphql-\(messages.joined(separator: "-"))"
            case .decoding:
                return "decoding"
            case .notFound:
                return "notFound"
            case .unknown(let error):
                return "unknown-\(error.localizedDescription)"
            }
        }
        
        var errorDescription: String? {
            switch self {
            case .connectivity:
                return "We couldn’t reach the Pokémon service. Check your connection and try again."
            case .configuration(let message):
                return message
            case .graphQL(let messages):
                return messages.joined(separator: "\n")
            case .decoding(let error):
                if let error {
                    return "We ran into an unexpected response: \(error.localizedDescription)"
                }
                return "We ran into an unexpected response."
            case .notFound:
                return "That Pokémon doesn’t seem to exist."
            case .unknown:
                return "Something went wrong. Please try again later."
            }
        }
    }
}

private extension PokemonStore {
    func fetchAndCacheList(limit: Int, offset: Int) async throws -> [PokemonSummary] {
        let response = try await httpClient.getPokemonList(limit: limit, offset: offset)
        let timestamp = Date()
        try cacheListResponse(response: response, limit: limit, offset: offset, timestamp: timestamp)
        return response.pokemon.map(PokemonSummary.init(dto:))
    }
    
    func fetchAndCacheDetails(id: Int) async throws -> PokemonDetails {
        guard let response = try await httpClient.getPokemon(id: id) else {
            logger.error("Pokemon with id \(id, privacy: .public) not found in response.")
            throw PokemonStoreError.notFound
        }
        
        guard let dto = response.pokemon.first, let details = PokemonDetails(dto: dto) else {
            logger.error("Pokemon detail payload missing or invalid for id \(id, privacy: .public).")
            throw PokemonStoreError.decoding(nil)
        }
        
        try cacheDetailsResponse(dto: dto, timestamp: Date())
        return details
    }
    
    func mapError(_ error: any Error) -> PokemonStoreError {
        if let urlError = error as? URLError {
            return .connectivity(urlError)
        }
        
        if let decodingError = error as? DecodingError {
            return .decoding(decodingError)
        }
        
        if let graphQLError = error as? Data.GraphQLError {
            switch graphQLError {
            case .errors(let issues):
                let messages = issues.map(\.message)
                return .graphQL(messages: messages)
            case .noData:
                return .configuration("The server returned an empty response.")
            }
        }
        
        if let requestError = error as? URLRequest.GraphQLRequestError {
            switch requestError {
            case .missingGraphQLFile:
                return .configuration("GraphQL query file is missing from the app bundle.")
            }
        }
        
        return .unknown(error)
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
        response: PokemonListModel,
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
                if case PokemonStoreError.notFound = error {
                    self.logger.error("Background refresh of pokemon details failed – not found for id \(id, privacy: .public)")
                } else {
                    self.logger.error("Background refresh of pokemon details failed: \(error, privacy: .public)")
                }
            }
        }
    }
}
