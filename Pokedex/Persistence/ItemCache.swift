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
    var payload: Data
    var updatedAt: Date
    
    init(id: Int, payload: Data, updatedAt: Date) {
        self.id = id
        self.payload = payload
        self.updatedAt = updatedAt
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
    var payload: Data
    var updatedAt: Date
    
    init(id: Int, payload: Data, updatedAt: Date) {
        self.id = id
        self.payload = payload
        self.updatedAt = updatedAt
    }
}

extension ItemListResponse.Item {
    func encodedPayload() throws -> Data {
        let encoder = JSONEncoder()
        return try encoder.encode(self)
    }
    
    static func decode(from data: Data) throws -> Self {
        let decoder = JSONDecoder()
        return try decoder.decode(Self.self, from: data)
    }
}

extension ItemDetailsResponse.Item {
    func encodedPayload() throws -> Data {
        let encoder = JSONEncoder()
        return try encoder.encode(self)
    }
    
    static func decode(from data: Data) throws -> Self {
        let decoder = JSONDecoder()
        return try decoder.decode(Self.self, from: data)
    }
}
