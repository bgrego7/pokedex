//
//  ItemStore.swift
//  Pokedex
//
//  Created by Branimir Gregov on 07.11.2025..
//

import Foundation
import OSLog
import SwiftData

@MainActor
@Observable
class ItemStore {
    private enum Constants {
        static let cacheTTL: TimeInterval = 60 * 15
    }
    
    struct CachedListResult {
        let items: [ItemSummary]
        let isStale: Bool
    }
    
    private let httpClient: any HTTPClientProtocol
    private let logger = Logger(subsystem: "pokedex", category: "ItemsStore")
    private let modelContext: ModelContext
    
    init(httpClient: any HTTPClientProtocol, modelContext: ModelContext) {
        self.httpClient = httpClient
        self.modelContext = modelContext
    }
    
    func getItemList(limit: Int, offset: Int) async throws -> [ItemSummary] {
        if let cached = try fetchCachedList(limit: limit, offset: offset) {
            if cached.isStale {
                scheduleListRefresh(limit: limit, offset: offset)
            }
            return cached.items
        }
        
        do {
            return try await fetchAndCacheList(limit: limit, offset: offset)
        } catch {
            logger.error("Failed to load items list: \(error, privacy: .public)")
            throw StoreError.mapError(error)
        }
    }
    
    func getItemDetails(id: Int) async throws -> ItemDetails {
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
            logger.error("Failed to load item details: \(error, privacy: .public)")
            throw StoreError.mapError(error)
        }
    }
    
    func searchItems(query: String) async throws -> [ItemSummary] {
        do {
            let response = try await httpClient.searchItems(query: query)
            let summaries = response.item.map(ItemSummary.init(dto:))
            try cacheSummaries(from: response.item, timestamp: Date())
            if modelContext.hasChanges {
                try modelContext.save()
            }
            return summaries
        } catch {
            logger.error("Failed to search items: \(error, privacy: .public)")
            if let cached = try searchCachedItems(query: query), !cached.isEmpty {
                return cached
            }
            throw StoreError.mapError(error)
        }
    }
}

// MARK: - Cache -
private extension ItemStore {
    func fetchAndCacheList(limit: Int, offset: Int) async throws -> [ItemSummary] {
        let response = try await httpClient.getItemList(limit: limit, offset: offset)
        let timestamp = Date()
        try cacheListResponse(response, limit: limit, offset: offset, timestamp: timestamp)
        return response.item.map(ItemSummary.init(dto:))
    }
    
    func fetchAndCacheDetails(id: Int) async throws -> ItemDetails {
        guard let response = try await httpClient.getItemDetails(id: id) else {
            logger.error("Item details response missing for id \(id, privacy: .public).")
            throw StoreError.notFound
        }
        
        guard let dto = response.item.first else {
            logger.error("Item details payload empty for id \(id, privacy: .public).")
            throw StoreError.notFound
        }
        
        let details = ItemDetails(dto: dto)
        try cacheDetailsResponse(dto: dto, timestamp: Date())
        return details
    }
    
    func fetchCachedList(limit: Int, offset: Int) throws -> CachedListResult? {
        let key = CachedItemListPage.makeKey(offset: offset, limit: limit)
        var descriptor = FetchDescriptor<CachedItemListPage>(
            predicate: #Predicate { page in
                page.cacheKey == key
            }
        )
        descriptor.fetchLimit = 1
        
        guard let page = try modelContext.fetch(descriptor).first else {
            return nil
        }
        
        let summaries = try page.itemIDs.compactMap { id -> ItemSummary? in
            guard let cached = try fetchSummaryEntity(id: id) else { return nil }
            return try makeSummary(from: cached)
        }
        
        guard summaries.count == page.itemIDs.count else {
            return nil
        }
        
        let isStale = Date().timeIntervalSince(page.updatedAt) > Constants.cacheTTL
        return CachedListResult(items: summaries, isStale: isStale)
    }
    
    func fetchSummaryEntity(id: Int) throws -> CachedItemSummary? {
        var descriptor = FetchDescriptor<CachedItemSummary>(
            predicate: #Predicate { cached in
                cached.id == id
            }
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }
    
    func fetchListPageEntity(offset: Int, limit: Int) throws -> CachedItemListPage? {
        let key = CachedItemListPage.makeKey(offset: offset, limit: limit)
        var descriptor = FetchDescriptor<CachedItemListPage>(
            predicate: #Predicate { page in
                page.cacheKey == key
            }
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }
    
    func makeSummary(from cached: CachedItemSummary) throws -> ItemSummary {
        let dto = try ItemListResponse.Item.decode(from: cached.payload)
        return ItemSummary(dto: dto)
    }
    
    func cacheListResponse(
        _ response: ItemListResponse,
        limit: Int,
        offset: Int,
        timestamp: Date
    ) throws {
        try cacheSummaries(from: response.item, timestamp: timestamp)
        
        let identifiers = response.item.map(\.id)
        if let page = try fetchListPageEntity(offset: offset, limit: limit) {
            page.update(offset: offset, limit: limit, itemIDs: identifiers, updatedAt: timestamp)
        } else {
            modelContext.insert(
                CachedItemListPage(
                    offset: offset,
                    limit: limit,
                    itemIDs: identifiers,
                    updatedAt: timestamp
                )
            )
        }
        
        if modelContext.hasChanges {
            try modelContext.save()
        }
    }
    
    func cacheSummaries(from elements: [ItemListResponse.Item], timestamp: Date) throws {
        guard !elements.isEmpty else { return }
        
        for element in elements {
            let payload = try element.encodedPayload()
            if let cached = try fetchSummaryEntity(id: element.id) {
                cached.payload = payload
                cached.updatedAt = timestamp
            } else {
                modelContext.insert(
                    CachedItemSummary(
                        id: element.id,
                        payload: payload,
                        updatedAt: timestamp
                    )
                )
            }
        }
    }
    
    func fetchCachedDetails(id: Int) throws -> (details: ItemDetails, isStale: Bool)? {
        var descriptor = FetchDescriptor<CachedItemDetails>(
            predicate: #Predicate { entry in
                entry.id == id
            }
        )
        descriptor.fetchLimit = 1
        
        guard let cached = try modelContext.fetch(descriptor).first else {
            return nil
        }
        
        do {
            let dto = try ItemDetailsResponse.Item.decode(from: cached.payload)
            let details = ItemDetails(dto: dto)
            let isStale = Date().timeIntervalSince(cached.updatedAt) > Constants.cacheTTL
            return (details, isStale)
        } catch {
            modelContext.delete(cached)
            if modelContext.hasChanges {
                try modelContext.save()
            }
            return nil
        }
    }
    
    func cacheDetailsResponse(dto: ItemDetailsResponse.Item, timestamp: Date) throws {
        let payload = try dto.encodedPayload()
        if let cached = try fetchCachedDetailsEntity(id: dto.id) {
            cached.payload = payload
            cached.updatedAt = timestamp
        } else {
            modelContext.insert(
                CachedItemDetails(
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
    
    func fetchCachedDetailsEntity(id: Int) throws -> CachedItemDetails? {
        var descriptor = FetchDescriptor<CachedItemDetails>(
            predicate: #Predicate { entry in
                entry.id == id
            }
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }
    
    func searchCachedItems(query: String) throws -> [ItemSummary]? {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        
        let descriptor = FetchDescriptor<CachedItemSummary>()
        let cachedSummaries = try modelContext.fetch(descriptor)
        guard !cachedSummaries.isEmpty else { return [] }
        
        let normalizedQuery = trimmed.lowercased()
        let numericQuery = Int(trimmed)
        
        return try cachedSummaries
            .compactMap { try makeSummary(from: $0) }
            .filter { summary in
                if let numericQuery, summary.id == numericQuery {
                    return true
                }
                
                let nameMatches = summary.name.lowercased().contains(normalizedQuery)
                let categoryMatches = summary.category?.name.lowercased().contains(normalizedQuery) ?? false
                let effectMatches = summary.shortEffect?.lowercased().contains(normalizedQuery) ?? false
                return nameMatches || categoryMatches || effectMatches
            }
    }
    
    func scheduleListRefresh(limit: Int, offset: Int) {
        Task { [weak self] in
            guard let self else { return }
            do {
                _ = try await self.fetchAndCacheList(limit: limit, offset: offset)
            } catch {
                self.logger.error("Background refresh of items list failed: \(error, privacy: .public)")
            }
        }
    }
    
    func scheduleDetailsRefresh(id: Int) {
        Task { [weak self] in
            guard let self else { return }
            do {
                _ = try await self.fetchAndCacheDetails(id: id)
            } catch let error as StoreError {
                if case .notFound = error {
                    self.logger.error("Background refresh failed – item \(id, privacy: .public) missing.")
                } else {
                    self.logger.error("Background refresh of item details failed: \(error, privacy: .public)")
                }
            } catch {
                self.logger.error("Background refresh of item details failed: \(error, privacy: .public)")
            }
        }
    }
}
