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
    
    private(set) var receivedListRequest: ListRequest?
    private(set) var receivedSearchQuery: String?
    private(set) var receivedDetailsId: Int?
    private(set) var receivedItemsListRequest: ItemListRequest?
    private(set) var receivedItemsSearchQuery: String?
    private(set) var receivedItemDetailsId: Int?
    private(set) var listCallCount = 0
    private(set) var searchCallCount = 0
    private(set) var detailsCallCount = 0
    private(set) var itemsListCallCount = 0
    private(set) var itemsSearchCallCount = 0
    private(set) var itemDetailsCallCount = 0
    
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
    
    func getPokemonDetails(id: Int) async throws -> PokemonDetailsModel? {
        if let detailsError {
            throw detailsError
        }
        detailsCallCount += 1
        receivedDetailsId = id
        return detailsResponse
    }
    
    func getItemList(limit: Int, offset: Int) async throws -> ItemListResponse {
        if let itemsListError {
            throw itemsListError
        }
        itemsListCallCount += 1
        receivedItemsListRequest = .init(limit: limit, offset: offset)
        return itemsListResponse
    }
    
    func searchItems(query: String) async throws -> ItemListResponse {
        if let itemsSearchError {
            throw itemsSearchError
        }
        itemsSearchCallCount += 1
        receivedItemsSearchQuery = query
        return itemsSearchResponse
    }
    
    func getItemDetails(id: Int) async throws -> ItemDetailsResponse? {
        if let itemDetailsError {
            throw itemDetailsError
        }
        itemDetailsCallCount += 1
        receivedItemDetailsId = id
        return itemDetailsResponse
    }
}
