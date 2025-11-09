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
    
    struct ItemListRequest {
        let limit: Int
        let offset: Int
    }
    
    var listResponse = PokemonListModel(pokemon: [])
    var searchResponse = PokemonListModel(pokemon: [])
    var detailsResponse: PokemonDetailsModel?
    var itemsListResponse = ItemListResponse(item: [])
    var itemsSearchResponse = ItemListResponse(item: [])
    var itemDetailsResponse: ItemDetailsResponse?
    var listError: (any Error)?
    var searchError: (any Error)?
    var detailsError: (any Error)?
    var itemsListError: (any Error)?
    var itemsSearchError: (any Error)?
    var itemDetailsError: (any Error)?
    var onListRequest: ((Int) -> Void)?
    var onDetailsRequest: ((Int) -> Void)?
    var onItemsListRequest: ((Int) -> Void)?
    var onItemDetailsRequest: ((Int) -> Void)?
    
    private(set) var receivedListRequest: ListRequest?
    private(set) var receivedSearchQuery: String?
    private(set) var receivedDetailsId: Int?
    private(set) var receivedItemsListRequest: ItemListRequest?
    private(set) var receivedItemsSearchQuery: String?
    private(set) var receivedItemDetailsId: Int?
    private(set) var listCallCount = 0
    private(set) var pokemonSearchCallCount = 0
    private(set) var detailsCallCount = 0
    private(set) var itemsListCallCount = 0
    private(set) var itemsSearchCallCount = 0
    private(set) var itemDetailsCallCount = 0
    
    func getPokemonList(limit: Int, offset: Int) async throws -> PokemonListModel {
        listCallCount += 1
        if let listError {
            throw listError
        }
        receivedListRequest = .init(limit: limit, offset: offset)
        onListRequest?(listCallCount)
        return listResponse
    }
    
    func searchPokemon(query: String) async throws -> PokemonListModel {
        pokemonSearchCallCount += 1
        if let searchError {
            throw searchError
        }
        receivedSearchQuery = query
        return searchResponse
    }
    
    func getPokemonDetails(id: Int) async throws -> PokemonDetailsModel? {
        detailsCallCount += 1
        if let detailsError {
            throw detailsError
        }
        receivedDetailsId = id
        onDetailsRequest?(detailsCallCount)
        return detailsResponse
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
