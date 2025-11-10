//
//  ItemCache.swift
//  Pokedex
//
//  Created by Branimir Gregov on 08.11.2025..
//

import Foundation
import SwiftData

@Model
final class CachedItemSummary {
    @Attribute(.unique) var id: Int
    var name: String
    var searchableName: String
    var category: CachedItemCategory?
    var searchableCategoryName: String
    var shortEffect: String?
    var searchableShortEffect: String
    var imageUrl: String?
    var updatedAt: Date
    
    init(
        id: Int,
        name: String,
        category: CachedItemCategory?,
        shortEffect: String?,
        imageUrl: String?,
        updatedAt: Date
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.shortEffect = shortEffect
        self.imageUrl = imageUrl
        self.updatedAt = updatedAt
        self.searchableName = Self.normalize(name)
        self.searchableCategoryName = Self.normalize(category?.name ?? "")
        self.searchableShortEffect = Self.normalize(shortEffect ?? "")
    }
    
    func update(
        name: String,
        category: CachedItemCategory?,
        shortEffect: String?,
        imageUrl: String?,
        timestamp: Date
    ) {
        self.name = name
        self.category = category
        self.shortEffect = shortEffect
        self.imageUrl = imageUrl
        self.updatedAt = timestamp
        self.searchableName = Self.normalize(name)
        self.searchableCategoryName = Self.normalize(category?.name ?? "")
        self.searchableShortEffect = Self.normalize(shortEffect ?? "")
    }
    
    private static func normalize(_ value: String) -> String {
        value.lowercased()
    }
}

@Model
final class CachedItemListPage {
    @Attribute(.unique) var cacheKey: String
    var offset: Int
    var limit: Int
    var itemIDs: [Int]
    var updatedAt: Date
    
    init(offset: Int, limit: Int, itemIDs: [Int], updatedAt: Date) {
        self.cacheKey = Self.makeKey(offset: offset, limit: limit)
        self.offset = offset
        self.limit = limit
        self.itemIDs = itemIDs
        self.updatedAt = updatedAt
    }
    
    static func makeKey(offset: Int, limit: Int) -> String {
        "\(offset)-\(limit)"
    }
    
    func update(offset: Int, limit: Int, itemIDs: [Int], updatedAt: Date) {
        self.offset = offset
        self.limit = limit
        self.itemIDs = itemIDs
        self.updatedAt = updatedAt
        self.cacheKey = Self.makeKey(offset: offset, limit: limit)
    }
}

@Model
final class CachedItemDetails {
    @Attribute(.unique) var id: Int
    var name: String
    var category: CachedItemCategory?
    var shortEffect: String?
    var effect: String?
    var imageUrl: String?
    var updatedAt: Date
    
    init(
        id: Int,
        name: String,
        category: CachedItemCategory?,
        shortEffect: String?,
        effect: String?,
        imageUrl: String?,
        updatedAt: Date
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.shortEffect = shortEffect
        self.effect = effect
        self.imageUrl = imageUrl
        self.updatedAt = updatedAt
    }
    
    func update(
        name: String,
        category: CachedItemCategory?,
        shortEffect: String?,
        effect: String?,
        imageUrl: String?,
        timestamp: Date
    ) {
        self.name = name
        self.category = category
        self.shortEffect = shortEffect
        self.effect = effect
        self.imageUrl = imageUrl
        self.updatedAt = timestamp
    }
}

struct CachedItemCategory: Codable, Equatable {
    let id: Int
    let name: String
}
