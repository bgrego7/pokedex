//
//  ItemStoreTests.swift
//  PokedexTests
//
//  Created by Branimir Gregov on 08.11.2025..
//

import Foundation
import SwiftData
import XCTest
@testable import Pokedex

@MainActor
final class ItemsStoreTests: XCTestCase {
    private var subject: ItemStore!
    private var httpClient: HTTPClientMock!
    private var container: ModelContainer!
    private var modelContext: ModelContext!
    
    override func setUp() {
        super.setUp()
        container = PersistenceContainer.makeContainer(isStoredInMemoryOnly: true)
        modelContext = ModelContext(container)
        httpClient = HTTPClientMock()
        subject = ItemStore(httpClient: httpClient, modelContext: modelContext)
    }
    
    override func tearDown() {
        container = nil
        modelContext = nil
        httpClient = nil
        subject = nil
        super.tearDown()
    }
    
    func test_whenFetchingItemsList_expectClientParametersAndMapping() async throws {
        httpClient.itemsListResponse = .init(item: [
            .fixture(
                id: 100,
                name: "Master Ball",
                categoryId: 34,
                categoryName: "Standard balls",
                shortEffect: "Catches a wild Pokémon every time.",
                primarySpriteURL: "https://example.com/master-ball.png"
            )
        ])
        
        let items = try await subject.getItemList(limit: 12, offset: 24)
        let first = try XCTUnwrap(items.first)
        
        XCTAssertEqual(httpClient.receivedItemsListRequest?.limit, 12)
        XCTAssertEqual(httpClient.receivedItemsListRequest?.offset, 24)
        XCTAssertEqual(first.id, 100)
        XCTAssertEqual(first.displayName, "Master Ball")
        XCTAssertEqual(first.category?.id, 34)
        XCTAssertEqual(first.category?.name, "Standard balls")
        XCTAssertEqual(first.shortEffect, "Catches a wild Pokémon every time.")
        XCTAssertEqual(first.imageUrl?.absoluteString, "https://example.com/master-ball.png")
    }
    
    func test_whenSearchingItems_expectForwardedQuery() async throws {
        httpClient.itemsSearchResponse = .init(item: [
            .fixture(id: 10, name: "Potion")
        ])
        
        let results = try await subject.searchItems(query: "Potion")
        XCTAssertEqual(httpClient.receivedItemsSearchQuery, "Potion")
        XCTAssertEqual(results.first?.displayName, "Potion")
    }
    
    func test_whenSearchFails_expectCachedFallback() async throws {
        httpClient.itemsListResponse = .init(item: [
            .fixture(id: 42, name: "Revive")
        ])
        _ = try await subject.getItemList(limit: 1, offset: 0)
        
        httpClient.itemsSearchError = URLError(.notConnectedToInternet)
        
        let cached = try await subject.searchItems(query: "Revive")
        XCTAssertEqual(cached.first?.name, "Revive")
    }
    
    func test_whenItemSearchResultsCached_expectReuseWhenOffline() async throws {
        httpClient.itemsSearchResponse = .init(item: [
            .fixture(id: 77, name: "Full Restore")
        ])
        let online = try await subject.searchItems(query: "Full Restore")
        XCTAssertEqual(online.first?.id, 77)
        
        httpClient.itemsSearchError = URLError(.cannotFindHost)
        let cached = try await subject.searchItems(query: "Full Restore")
        XCTAssertEqual(cached.first?.id, 77)
        XCTAssertEqual(cached.first?.name, "Full Restore")
        XCTAssertEqual(httpClient.itemsSearchCallCount, 2)
    }
    
    func test_whenItemDetailsCached_andClientFails_expectCachedResponse() async throws {
        httpClient.itemDetailsResponse = .init(item: [
            .fixture(id: 1, name: "Ultra Ball")
        ])
        
        let first = try await subject.getItemDetails(id: 1)
        XCTAssertEqual(httpClient.itemDetailsCallCount, 1)
        
        httpClient.itemDetailsResponse = nil
        httpClient.itemDetailsError = URLError(.timedOut)
        
        let cached = try await subject.getItemDetails(id: 1)
        XCTAssertEqual(first, cached)
        XCTAssertEqual(httpClient.itemDetailsCallCount, 1)
    }
}

// MARK: - Fixtures -
private extension ItemListResponse.Item {
    static func fixture(
        id: Int = 1,
        name: String = "Master Ball",
        categoryId: Int = 34,
        categoryName: String = "Standard balls",
        shortEffect: String = "Catches a wild Pokémon.",
        primarySpriteURL: String? = "https://example.com/item.png"
    ) -> Self {
        .init(
            id: id,
            names: [.init(name: name)],
            category: .init(
                id: categoryId,
                categoryNames: [.init(name: categoryName)]
            ),
            effectTexts: [.init(shortEffect: shortEffect)],
            sprites: [.init(primary: primarySpriteURL)]
        )
    }
}

private extension ItemDetailsResponse.Item {
    static func fixture(
        id: Int = 1,
        name: String = "Master Ball",
        categoryId: Int = 34,
        categoryName: String = "Standard balls",
        shortEffect: String = "Catches a wild Pokémon.",
        effect: String = "Ultimate catching device.",
        imageURL: String? = "https://example.com/item.png"
    ) -> Self {
        .init(
            id: id,
            names: [.init(name: name)],
            category: .init(
                id: categoryId,
                categoryNames: [.init(name: categoryName)]
            ),
            effectTexts: [
                .init(effect: effect, shortEffect: shortEffect)
            ],
            sprites: [.init(image: imageURL)]
        )
    }
}
