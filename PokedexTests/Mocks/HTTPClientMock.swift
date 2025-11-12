//
//  HTTPClientMock.swift
//  PokedexTests
//
//  Created by Branimir Gregov on 08.11.2025..
//

import Foundation
@testable import Pokedex

final class HTTPClientMock: HTTPClientProtocol {
    struct ListRequest {
        let limit: Int
        let offset: Int
    }
    
    var pokemonListResponse = PokemonListResponse(pokemon: [])
    var pokemonSearchResponse = PokemonListResponse(pokemon: [])
    var pokemonDetailsResponse: PokemonDetailsResponse?
    var itemsListResponse = ItemListResponse(item: [])
    var itemsSearchResponse = ItemListResponse(item: [])
    var itemDetailsResponse: ItemDetailsResponse?
    var pokemonListError: (any Error)?
    var pokemonSearchError: (any Error)?
    var pokemonDetailsError: (any Error)?
    var itemsListError: (any Error)?
    var itemsSearchError: (any Error)?
    var itemDetailsError: (any Error)?
    var onPokemonListRequest: ((Int) -> Void)?
    var onPokemonDetailsRequest: ((Int) -> Void)?
    var onItemsListRequest: ((Int) -> Void)?
    var onItemDetailsRequest: ((Int) -> Void)?
    
    private(set) var receivedPokemonListRequest: ListRequest?
    private(set) var receivedPokemonSearchQuery: String?
    private(set) var receivedPokemonDetailsId: Int?
    private(set) var receivedItemsListRequest: ListRequest?
    private(set) var receivedItemsSearchQuery: String?
    private(set) var receivedItemDetailsId: Int?
    private(set) var pokemonListCallCount = 0
    private(set) var pokemonSearchCallCount = 0
    private(set) var pokemonDetailsCallCount = 0
    private(set) var itemsListCallCount = 0
    private(set) var itemsSearchCallCount = 0
    private(set) var itemDetailsCallCount = 0
    
    func getPokemonList(limit: Int, offset: Int) async throws -> PokemonListResponse {
        pokemonListCallCount += 1
        if let pokemonListError {
            throw pokemonListError
        }
        receivedPokemonListRequest = .init(limit: limit, offset: offset)
        onPokemonListRequest?(pokemonListCallCount)
        return pokemonListResponse
    }
    
    func searchPokemon(query: String) async throws -> PokemonListResponse {
        pokemonSearchCallCount += 1
        if let pokemonSearchError {
            throw pokemonSearchError
        }
        receivedPokemonSearchQuery = query
        return pokemonSearchResponse
    }
    
    func getPokemonDetails(id: Int) async throws -> PokemonDetailsResponse? {
        pokemonDetailsCallCount += 1
        if let pokemonDetailsError {
            throw pokemonDetailsError
        }
        receivedPokemonDetailsId = id
        onPokemonDetailsRequest?(pokemonDetailsCallCount)
        return pokemonDetailsResponse
    }
    
    func getItemList(limit: Int, offset: Int) async throws -> ItemListResponse {
        itemsListCallCount += 1
        if let itemsListError {
            throw itemsListError
        }
        receivedItemsListRequest = .init(limit: limit, offset: offset)
        onItemsListRequest?(itemsListCallCount)
        return itemsListResponse
    }
    
    func searchItems(query: String) async throws -> ItemListResponse {
        itemsSearchCallCount += 1
        if let itemsSearchError {
            throw itemsSearchError
        }
        receivedItemsSearchQuery = query
        return itemsSearchResponse
    }
    
    func getItemDetails(id: Int) async throws -> ItemDetailsResponse? {
        itemDetailsCallCount += 1
        if let itemDetailsError {
            throw itemDetailsError
        }
        receivedItemDetailsId = id
        onItemDetailsRequest?(itemDetailsCallCount)
        return itemDetailsResponse
    }
}
