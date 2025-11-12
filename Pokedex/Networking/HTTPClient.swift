//
//  HTTPClient.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import Foundation
import OSLog

final class HTTPClient: HTTPClientProtocol {
    let graphQLURL: URL = URL(string: "https://graphql.pokeapi.co/v1beta2")!
    private let logger = Logger(subsystem: "pokedex", category: "HTTPClient")
    
    func getPokemonList(limit: Int, offset: Int) async throws -> PokemonListResponse {
        do {
            let request = try URLRequest.graphQL(
                url: graphQLURL,
                queryFilename: "PokemonListQuery",
                variables: ["limit": limit, "offset": offset]
            )
            let (data, _) = try await URLSession.shared.data(for: request)
            return try data.decodeGraphQL()
        } catch {
            logger.error("Failed to fetch pokemon list: \(error, privacy: .public)")
            throw error
        }
    }
    
    func searchPokemon(query: String) async throws -> PokemonListResponse {
        do {
            let request = try URLRequest.graphQL(
                url: graphQLURL,
                queryFilename: "PokemonSearchQuery",
                variables: ["regex_query": "%\(query)%", "int_query": Int(query) ?? -1]
            )
            let (data, _) = try await URLSession.shared.data(for: request)
            return try data.decodeGraphQL()
        } catch {
            logger.error("Failed to search pokemon with query '\(query, privacy: .public)': \(error, privacy: .public)")
            throw error
        }
    }
    
    func getPokemonDetails(id: Int) async throws -> PokemonDetailsResponse? {
        do {
            let request = try URLRequest.graphQL(
                url: graphQLURL,
                queryFilename: "PokemonDetailsQuery",
                variables: ["pokemon_id": id]
            )
            let (data, _) = try await URLSession.shared.data(for: request)
            return try data.decodeGraphQL()
        } catch {
            logger.error("Failed to fetch pokemon details for id \(id, privacy: .public): \(error, privacy: .public)")
            throw error
        }
    }
    
    func getItemList(limit: Int, offset: Int) async throws -> ItemListResponse {
        do {
            let request = try URLRequest.graphQL(
                url: graphQLURL,
                queryFilename: "ItemListQuery",
                variables: ["limit": limit, "offset": offset]
            )
            let (data, _) = try await URLSession.shared.data(for: request)
            return try data.decodeGraphQL(ItemListResponse.self)
        } catch {
            logger.error("Failed to fetch items list: \(error, privacy: .public)")
            throw error
        }
    }
    
    func searchItems(query: String) async throws -> ItemListResponse {
        do {
            let request = try URLRequest.graphQL(
                url: graphQLURL,
                queryFilename: "ItemSearchQuery",
                variables: ["regex_query": "%\(query)%", "int_query": Int(query) ?? -1]
            )
            let (data, _) = try await URLSession.shared.data(for: request)
            return try data.decodeGraphQL(ItemListResponse.self)
        } catch {
            logger.error("Failed to search items with query '\(query, privacy: .public)': \(error, privacy: .public)")
            throw error
        }
    }
    
    func getItemDetails(id: Int) async throws -> ItemDetailsResponse? {
        do {
            let request = try URLRequest.graphQL(
                url: graphQLURL,
                queryFilename: "ItemDetailsQuery",
                variables: ["item_id": id]
            )
            let (data, _) = try await URLSession.shared.data(for: request)
            return try data.decodeGraphQL(ItemDetailsResponse.self)
        } catch {
            logger.error("Failed to fetch item details for id \(id, privacy: .public): \(error, privacy: .public)")
            throw error
        }
    }
}
