//
//  pokedexTests.swift
//  pokedexTests
//
//  Created by Branimir Gregov on 15.10.2025..
//

import XCTest
@testable import pokedex

// MARK: - PokemonStoreTests -
@MainActor
final class PokemonStoreTests: XCTestCase {
    private var subject: PokemonStore!
    private var httpClient: HTTPClientMock!
    
    override func setUp() {
        super.setUp()
        httpClient = HTTPClientMock()
        subject = PokemonStore(httpClient: httpClient)
    }
    
    override func tearDown() {
        httpClient = nil
        subject = nil
        super.tearDown()
    }
    
    func test_whenFetchingPokemonList_expectClientParameters() async {
        httpClient.listResponse = .init(pokemon: [.fixture(id: 1), .fixture(id: 2)])
        
        let response = await subject.getPokemonList(limit: 24, offset: 48)
        let ids = response.pokemon.map { $0.id }
        
        XCTAssertEqual(httpClient.receivedListRequest?.limit, 24)
        XCTAssertEqual(httpClient.receivedListRequest?.offset, 48)
        XCTAssertEqual(ids, [1, 2])
    }
    
    func test_whenSearchingPokemon_expectForwardedQuery() async {
        httpClient.searchResponse = .init(pokemon: [.fixture(id: 25, name: "pikachu")])
        
        let response = await subject.searchPokemon(query: "PiKachu")
        let firstName = response.pokemon.first?.name
        
        XCTAssertEqual(httpClient.receivedSearchQuery, "PiKachu")
        XCTAssertEqual(firstName, "pikachu")
    }
    
    func test_whenRequestingDetails_expectOptionalResponse() async {
        await MainActor.run { httpClient.detailsResponse = .preview }
        
        let response = await subject.getPokemon(id: 1)
        let firstId = response?.pokemon.first?.id
        
        XCTAssertEqual(httpClient.receivedDetailsId, 1)
        XCTAssertEqual(firstId, 1)
    }
    
    func test_whenDetailsMissing_expectNilResponse() async {
        httpClient.detailsResponse = nil
        
        let response = await subject.getPokemon(id: 999)
        
        XCTAssertEqual(httpClient.receivedDetailsId, 999)
        XCTAssertNil(response)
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
    
    private(set) var receivedListRequest: ListRequest?
    private(set) var receivedSearchQuery: String?
    private(set) var receivedDetailsId: Int?
    
    func getPokemonList(limit: Int, offset: Int) async -> PokemonListModel {
        receivedListRequest = .init(limit: limit, offset: offset)
        return listResponse
    }
    
    func searchPokemon(query: String) async -> PokemonListModel {
        receivedSearchQuery = query
        return searchResponse
    }
    
    func getPokemon(id: Int) async -> PokemonDetailsModel? {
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

