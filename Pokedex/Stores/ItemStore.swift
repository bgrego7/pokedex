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
            if let cached = try searchCachedItems(query: query) {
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
            return makeSummary(from: cached)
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
    
    func makeSummary(from cached: CachedItemSummary) -> ItemSummary {
        ItemSummary(
            id: cached.id,
            name: cached.name,
            category: makeCategory(from: cached.category),
            shortEffect: cached.shortEffect,
            imageUrl: cached.imageUrl.flatMap(URL.init(string:))
        )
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
            let name = element.names.first?.name ?? ""
            let category = makeCategory(from: element.category)
            let shortEffect = element.effectTexts?.first?.shortEffect
            let imageUrl = element.sprites.first?.primary
            
            if let cached = try fetchSummaryEntity(id: element.id) {
                cached.update(
                    name: name,
                    category: category,
                    shortEffect: shortEffect,
                    imageUrl: imageUrl,
                    timestamp: timestamp
                )
            } else {
                modelContext.insert(
                    CachedItemSummary(
                        id: element.id,
                        name: name,
                        category: category,
                        shortEffect: shortEffect,
                        imageUrl: imageUrl,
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
        
        let details = makeDetails(from: cached)
        let isStale = Date().timeIntervalSince(cached.updatedAt) > Constants.cacheTTL
        return (details, isStale)
    }
    
    func cacheDetailsResponse(dto: ItemDetailsResponse.Item, timestamp: Date) throws {
        let name = dto.names.first?.name ?? ""
        let category = makeCategory(from: dto.category)
        let shortEffect = dto.effectTexts?.first?.shortEffect
        let effect = dto.effectTexts?.first?.effect
        let imageUrl = dto.sprites.first?.image
        
        if let cached = try fetchCachedDetailsEntity(id: dto.id) {
            cached.update(
                name: name,
                category: category,
                shortEffect: shortEffect,
                effect: effect,
                imageUrl: imageUrl,
                timestamp: timestamp
            )
        } else {
            modelContext.insert(
                CachedItemDetails(
                    id: dto.id,
                    name: name,
                    category: category,
                    shortEffect: shortEffect,
                    effect: effect,
                    imageUrl: imageUrl,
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
        
        let normalizedQuery = trimmed.lowercased()
        let predicate: Predicate<CachedItemSummary>
        if let numericQuery = Int(trimmed) {
            predicate = #Predicate { summary in
                summary.id == numericQuery ||
                summary.searchableName.contains(normalizedQuery) ||
                summary.searchableCategoryName.contains(normalizedQuery) ||
                summary.searchableShortEffect.contains(normalizedQuery)
            }
        } else {
            predicate = #Predicate { summary in
                summary.searchableName.contains(normalizedQuery) ||
                summary.searchableCategoryName.contains(normalizedQuery) ||
                summary.searchableShortEffect.contains(normalizedQuery)
            }
        }
        
        let descriptor = FetchDescriptor<CachedItemSummary>(predicate: predicate)
        let results = try modelContext.fetch(descriptor)
        guard !results.isEmpty else { return [] }
        return results.map(makeSummary)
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
    
    func makeCategory(from cached: CachedItemCategory?) -> ItemSummary.Category? {
        guard let cached else { return nil }
        return ItemSummary.Category(id: cached.id, name: cached.name)
    }
    
    func makeCategory(from category: ItemListResponse.Item.ItemCategory?) -> CachedItemCategory? {
        guard
            let category,
            let name = category.categoryNames.first?.name
        else {
            return nil
        }
        return CachedItemCategory(id: category.id, name: name)
    }
    
    func makeCategory(from category: ItemDetailsResponse.Item.ItemCategory?) -> CachedItemCategory? {
        guard
            let category,
            let name = category.categoryNames.first?.name
        else {
            return nil
        }
        return CachedItemCategory(id: category.id, name: name)
    }
    
    func makeDetails(from cached: CachedItemDetails) -> ItemDetails {
        ItemDetails(
            id: cached.id,
            name: cached.name,
            category: makeCategory(from: cached.category),
            shortEffect: cached.shortEffect,
            effect: cached.effect,
            imageUrl: cached.imageUrl.flatMap(URL.init(string:))
        )
    }
}
