//
//  PokemonStoreTests.swift
//  PokedexTests
//
//  Created by Branimir Gregov on 08.11.2025..
//

import Foundation
import SwiftData
import XCTest
@testable import Pokedex

@MainActor
final class PokemonStoreTests: XCTestCase {
    private var subject: PokemonStore!
    private var httpClient: HTTPClientMock!
    private var container: ModelContainer!
    private var modelContext: ModelContext!
    
    override func setUp() {
        super.setUp()
        container = PersistenceContainer.makeContainer(isStoredInMemoryOnly: true)
        modelContext = ModelContext(container)
        httpClient = HTTPClientMock()
        subject = PokemonStore(httpClient: httpClient, modelContext: modelContext)
    }
    
    override func tearDown() {
        container = nil
        modelContext = nil
        httpClient = nil
        subject = nil
        super.tearDown()
    }
    
    func test_whenFetchingPokemonList_expectClientParameters() async throws {
        httpClient.pokemonListResponse = .init(pokemon: [.fixture(id: 1), .fixture(id: 2)])
        
        let response = try await subject.getPokemonList(limit: 24, offset: 48)
        let ids = response.map(\.id)
        
        XCTAssertEqual(httpClient.receivedPokemonListRequest?.limit, 24)
        XCTAssertEqual(httpClient.receivedPokemonListRequest?.offset, 48)
        XCTAssertEqual(ids, [1, 2])
    }
    
    func test_whenSearchingPokemon_expectForwardedQuery() async throws {
        httpClient.pokemonSearchResponse = .init(pokemon: [.fixture(id: 25, name: "pikachu")])
        
        let response = try await subject.searchPokemon(query: "PiKachu")
        let firstName = response.first?.name
        
        XCTAssertEqual(httpClient.receivedPokemonSearchQuery, "PiKachu")
        XCTAssertEqual(firstName, "pikachu")
    }
    
    func test_whenRequestingDetails_expectOptionalResponse() async throws {
        httpClient.pokemonDetailsResponse = .preview
        
        let response = try await subject.getPokemonDetails(id: 1)
        let firstId = response.id
        
        XCTAssertEqual(httpClient.receivedPokemonDetailsId, 1)
        XCTAssertEqual(firstId, 1)
    }
    
    func test_whenDetailsMissing_expectNilResponse() async {
        httpClient.pokemonDetailsResponse = nil
        
        do {
            _ = try await subject.getPokemonDetails(id: 999)
            XCTFail("Expected notFound error")
        } catch let error as StoreError {
            guard case .notFound = error else {
                return XCTFail("Expected notFound error, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
        
        XCTAssertEqual(httpClient.receivedPokemonDetailsId, 999)
    }
    
    func test_whenListingPokemon_expectDomainSummaryMapping() async throws {
        httpClient.pokemonListResponse = .init(pokemon: [
            .fixture(id: 8, name: "gengar", typeId: PokemonType.ghost.rawValue, primarySpriteURL: "https://example.com/8.png")
        ])
        
        let summaries = try await subject.getPokemonList(limit: 10, offset: 0)
        let summary = try XCTUnwrap(summaries.first)
        
        XCTAssertEqual(summary.id, 8)
        XCTAssertEqual(summary.displayName, "Gengar")
        XCTAssertEqual(summary.numberText, "#008")
        XCTAssertEqual(summary.types.first, .ghost)
        XCTAssertEqual(summary.imageUrl?.absoluteString, "https://example.com/8.png")
    }
    
    func test_whenFetchingDetails_expectDomainMapping() async throws {
        httpClient.pokemonDetailsResponse = .preview
        
        let details = try await subject.getPokemonDetails(id: 1)
        
        XCTAssertEqual(details.displayName, "Bulbasaur")
        XCTAssertEqual(details.numberText, "#001")
        XCTAssertEqual(details.heightText, "0.7 m")
        XCTAssertEqual(details.weightText, "6.9 kg")
        XCTAssertEqual(details.types.map(\.displayName), ["Grass", "Poison"])
        XCTAssertFalse(details.stats.isEmpty)
        XCTAssertFalse(details.evolutions.isEmpty)
    }
    
    func test_whenClientThrowsURLError_expectConnectivityError() async {
        httpClient.pokemonListError = URLError(.notConnectedToInternet)
        
        do {
            _ = try await subject.getPokemonList(limit: 24, offset: 0)
            XCTFail("Expected connectivity error")
        } catch let error as StoreError {
            guard case .connectivity(let urlError) = error else {
                return XCTFail("Expected connectivity error, got \(error)")
            }
            XCTAssertEqual(urlError.code, .notConnectedToInternet)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func test_whenListIsCached_andClientFails_expectCachedResponse() async throws {
        httpClient.pokemonListResponse = .init(pokemon: [.fixture(id: 1), .fixture(id: 2)])
        
        let first = try await subject.getPokemonList(limit: 2, offset: 0)
        XCTAssertEqual(httpClient.pokemonListCallCount, 1)
        
        httpClient.pokemonListError = URLError(.timedOut)
        let cached = try await subject.getPokemonList(limit: 2, offset: 0)
        
        XCTAssertEqual(first, cached)
        XCTAssertEqual(httpClient.pokemonListCallCount, 1, "Expected cached response to avoid network call")
    }
    
    func test_whenDetailsCached_andClientFails_expectCachedResponse() async throws {
        httpClient.pokemonDetailsResponse = .preview
        
        let first = try await subject.getPokemonDetails(id: 1)
        XCTAssertEqual(httpClient.pokemonDetailsCallCount, 1)
        
        httpClient.pokemonDetailsResponse = nil
        httpClient.pokemonDetailsError = URLError(.cannotFindHost)
        
        let cached = try await subject.getPokemonDetails(id: 1)
        XCTAssertEqual(first, cached)
        XCTAssertEqual(httpClient.pokemonDetailsCallCount, 1, "Expected cached details to avoid network call")
    }
    
    func test_whenSearchFails_expectCachedFallback() async throws {
        httpClient.pokemonListResponse = .init(pokemon: [.fixture(id: 25, name: "pikachu")])
        _ = try await subject.getPokemonList(limit: 1, offset: 0)
        
        httpClient.pokemonSearchError = URLError(.notConnectedToInternet)
        
        let results = try await subject.searchPokemon(query: "Pikachu")
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.id, 25)
    }
    
    func test_whenGraphQLErrorThrown_expectStoreErrorGraphQL() async {
        let gqlError = Data.GraphQLError.Error(message: "Boom", locations: nil)
        httpClient.pokemonListError = Data.GraphQLError.errors([gqlError])
        
        do {
            _ = try await subject.getPokemonList(limit: 1, offset: 0)
            XCTFail("Expected graphQL error")
        } catch let error as StoreError {
            guard case .graphQL(let messages) = error else {
                return XCTFail("Expected graphQL error, got \(error)")
            }
            XCTAssertEqual(messages, ["Boom"])
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func test_whenSearchResultsCached_expectReuseWhenOffline() async throws {
        httpClient.pokemonSearchResponse = .init(pokemon: [.fixture(id: 7, name: "squirtle")])
        let online = try await subject.searchPokemon(query: "Squirtle")
        XCTAssertEqual(online.first?.id, 7)
        
        httpClient.pokemonSearchError = URLError(.notConnectedToInternet)
        let cached = try await subject.searchPokemon(query: "Squirtle")
        XCTAssertEqual(cached.first?.id, 7)
        XCTAssertEqual(httpClient.pokemonSearchCallCount, 2)
    }
    
    func test_whenCachedListIsStale_expectBackgroundRefreshScheduled() async throws {
        httpClient.pokemonListResponse = .init(pokemon: [.fixture(id: 3, name: "venusaur")])
        let refreshExpectation = expectation(description: "background list refresh")
        httpClient.onPokemonListRequest = { callCount in
            if callCount == 2 {
                refreshExpectation.fulfill()
            }
        }
        _ = try await subject.getPokemonList(limit: 2, offset: 0)
        try markPokemonListPageAsStale(limit: 2, offset: 0)
        _ = try await subject.getPokemonList(limit: 2, offset: 0)
        XCTAssertEqual(httpClient.pokemonListCallCount, 1, "Expected cached list to avoid immediate network call")
        await fulfillment(of: [refreshExpectation], timeout: 2.0)
    }
    
    func test_whenCachedDetailsAreStale_expectBackgroundRefreshScheduled() async throws {
        await MainActor.run { httpClient.pokemonDetailsResponse = .preview }
        let refreshExpectation = expectation(description: "background details refresh")
        httpClient.onPokemonDetailsRequest = { callCount in
            if callCount == 2 {
                refreshExpectation.fulfill()
            }
        }
        let first = try await subject.getPokemonDetails(id: 1)
        XCTAssertEqual(first.id, 1)
        try markPokemonDetailsAsStale(id: 1)
        let cached = try await subject.getPokemonDetails(id: 1)
        XCTAssertEqual(cached.id, first.id)
        XCTAssertEqual(httpClient.pokemonDetailsCallCount, 1, "Expected cached details to avoid immediate network call")
        await fulfillment(of: [refreshExpectation], timeout: 2.0)
    }
}

// MARK: - Fixtures -
private extension PokemonListResponse.Element {
    static func fixture(
        id: Int = 1,
        name: String = "bulbasaur",
        typeId: Int = 12,
        primarySpriteURL: String? = nil,
        fallbackSpriteURL: String? = nil
    ) -> Self {
        .init(
            id: id,
            name: name,
            pokemonTypes: [.init(typeId: typeId)],
            sprites: [
                .init(
                    primary: primarySpriteURL ?? "https://example.com/\(id).png",
                    fallback: fallbackSpriteURL ?? "https://fallback.com/\(id).png"
                )
            ]
        )
    }
}

private extension PokemonStoreTests {
    func markPokemonListPageAsStale(limit: Int, offset: Int) throws {
        let key = CachedPokemonListPage.makeKey(offset: offset, limit: limit)
        var descriptor = FetchDescriptor<CachedPokemonListPage>(
            predicate: #Predicate { $0.cacheKey == key }
        )
        descriptor.fetchLimit = 1
        guard let page = try modelContext.fetch(descriptor).first else {
            return XCTFail("Expected cached page")
        }
        page.updatedAt = Date(timeIntervalSince1970: 0)
        try modelContext.save()
    }
    
    func markPokemonDetailsAsStale(id: Int) throws {
        var descriptor = FetchDescriptor<CachedPokemonDetails>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1
        guard let entry = try modelContext.fetch(descriptor).first else {
            return XCTFail("Expected cached details entry")
        }
        entry.updatedAt = Date(timeIntervalSince1970: 0)
        try modelContext.save()
    }
}
