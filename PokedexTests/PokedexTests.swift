//
//  PokedexTests.swift
//  pokedexTests
//
//  Created by Branimir Gregov on 15.10.2025..
//

import SwiftData
import XCTest
@testable import Pokedex

// MARK: - PokemonStoreTests -
@MainActor
final class PokemonStoreTests: XCTestCase {
    private var subject: PokemonStore!
    private var httpClient: HTTPClientMock!
    private var container: ModelContainer!
    private var modelContext: ModelContext!
    
    override func setUp() {
        super.setUp()
        container = PokemonCache.makeContainer(isStoredInMemoryOnly: true)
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
        httpClient.listResponse = .init(pokemon: [.fixture(id: 1), .fixture(id: 2)])
        
        let response = try await subject.getPokemonList(limit: 24, offset: 48)
        let ids = response.map(\.id)
        
        XCTAssertEqual(httpClient.receivedListRequest?.limit, 24)
        XCTAssertEqual(httpClient.receivedListRequest?.offset, 48)
        XCTAssertEqual(ids, [1, 2])
    }
    
    func test_whenSearchingPokemon_expectForwardedQuery() async throws {
        httpClient.searchResponse = .init(pokemon: [.fixture(id: 25, name: "pikachu")])
        
        let response = try await subject.searchPokemon(query: "PiKachu")
        let firstName = response.first?.name
        
        XCTAssertEqual(httpClient.receivedSearchQuery, "PiKachu")
        XCTAssertEqual(firstName, "pikachu")
    }
    
    func test_whenRequestingDetails_expectOptionalResponse() async throws {
        await MainActor.run { httpClient.detailsResponse = .preview }
        
        let response = try await subject.getPokemon(id: 1)
        let firstId = response.id
        
        XCTAssertEqual(httpClient.receivedDetailsId, 1)
        XCTAssertEqual(firstId, 1)
    }
    
    func test_whenDetailsMissing_expectNilResponse() async {
        httpClient.detailsResponse = nil
        
        do {
            _ = try await subject.getPokemon(id: 999)
            XCTFail("Expected notFound error")
        } catch let error as PokemonStore.PokemonStoreError {
            guard case .notFound = error else {
                return XCTFail("Expected notFound error, got \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
        
        XCTAssertEqual(httpClient.receivedDetailsId, 999)
    }
    
    func test_whenListingPokemon_expectDomainSummaryMapping() async throws {
        httpClient.listResponse = .init(pokemon: [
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
        await MainActor.run { httpClient.detailsResponse = .preview }
        
        let details = try await subject.getPokemon(id: 1)
        
        XCTAssertEqual(details.displayName, "Bulbasaur")
        XCTAssertEqual(details.numberText, "#001")
        XCTAssertEqual(details.heightText, "0.7 m")
        XCTAssertEqual(details.weightText, "6.9 kg")
        XCTAssertEqual(details.types.map(\.displayName), ["Grass", "Poison"])
        XCTAssertFalse(details.stats.isEmpty)
        XCTAssertFalse(details.evolutions.isEmpty)
    }
    
    func test_whenClientThrowsURLError_expectConnectivityError() async {
        httpClient.listError = URLError(.notConnectedToInternet)
        
        do {
            _ = try await subject.getPokemonList(limit: 24, offset: 0)
            XCTFail("Expected connectivity error")
        } catch let error as PokemonStore.PokemonStoreError {
            guard case .connectivity(let urlError) = error else {
                return XCTFail("Expected connectivity error, got \(error)")
            }
            XCTAssertEqual(urlError.code, .notConnectedToInternet)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func test_whenListIsCached_andClientFails_expectCachedResponse() async throws {
        httpClient.listResponse = .init(pokemon: [.fixture(id: 1), .fixture(id: 2)])
        
        let first = try await subject.getPokemonList(limit: 2, offset: 0)
        XCTAssertEqual(httpClient.listCallCount, 1)
        
        httpClient.listError = URLError(.timedOut)
        let cached = try await subject.getPokemonList(limit: 2, offset: 0)
        
        XCTAssertEqual(first, cached)
        XCTAssertEqual(httpClient.listCallCount, 1, "Expected cached response to avoid network call")
    }
    
    func test_whenDetailsCached_andClientFails_expectCachedResponse() async throws {
        await MainActor.run { httpClient.detailsResponse = .preview }
        
        let first = try await subject.getPokemon(id: 1)
        XCTAssertEqual(httpClient.detailsCallCount, 1)
        
        httpClient.detailsResponse = nil
        httpClient.detailsError = URLError(.cannotFindHost)
        
        let cached = try await subject.getPokemon(id: 1)
        XCTAssertEqual(first, cached)
        XCTAssertEqual(httpClient.detailsCallCount, 1, "Expected cached details to avoid network call")
    }
    
    func test_whenSearchFails_expectCachedFallback() async throws {
        httpClient.listResponse = .init(pokemon: [.fixture(id: 25, name: "pikachu")])
        _ = try await subject.getPokemonList(limit: 1, offset: 0)
        
        httpClient.searchError = URLError(.notConnectedToInternet)
        
        let results = try await subject.searchPokemon(query: "Pikachu")
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.id, 25)
    }
}

// MARK: - Test doubles -
private final class HTTPClientMock: HTTPClientProtocol {
    struct ListRequest {
        let limit: Int
        let offset: Int
    }
    
    var listResponse = PokemonListModel(pokemon: [])
    var searchResponse = PokemonListModel(pokemon: [])
    var detailsResponse: PokemonDetailsModel?
    var listError: (any Error)?
    var searchError: (any Error)?
    var detailsError: (any Error)?
    
    private(set) var receivedListRequest: ListRequest?
    private(set) var receivedSearchQuery: String?
    private(set) var receivedDetailsId: Int?
    private(set) var listCallCount = 0
    private(set) var searchCallCount = 0
    private(set) var detailsCallCount = 0
    
    func getPokemonList(limit: Int, offset: Int) async throws -> PokemonListModel {
        if let listError {
            throw listError
        }
        listCallCount += 1
        receivedListRequest = .init(limit: limit, offset: offset)
        return listResponse
    }
    
    func searchPokemon(query: String) async throws -> PokemonListModel {
        if let searchError {
            throw searchError
        }
        searchCallCount += 1
        receivedSearchQuery = query
        return searchResponse
    }
    
    func getPokemon(id: Int) async throws -> PokemonDetailsModel? {
        if let detailsError {
            throw detailsError
        }
        detailsCallCount += 1
        receivedDetailsId = id
        return detailsResponse
    }
}

// MARK: - Fixtures -
private extension PokemonListModel.Element {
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
