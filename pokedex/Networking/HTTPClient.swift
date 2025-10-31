//
//  HTTPClient.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import Foundation

final class HTTPClient: HTTPClientProtocol {
    let graphQLURL: URL = URL(string: "https://graphql.pokeapi.co/v1beta2")!
    
    func getPokemonList(limit: Int, offset: Int) async -> PokemonListModel {
        do {
            let request = try URLRequest.graphQL(
                url: graphQLURL,
                queryFilename: "PokemonListQuery",
                variables: ["limit": limit, "offset": offset]
            )
            let (data, _) = try await URLSession.shared.data(for: request)
            return try data.decodeGraphQL()
        } catch {
            print("Error fetching pokemon list: \(error)")
            return PokemonListModel(pokemon: [])
        }
    }
    
    func searchPokemon(query: String) async -> PokemonListModel {
        do {
            let request = try URLRequest.graphQL(
                url: graphQLURL,
                queryFilename: "PokemonSearchQuery",
                variables: ["regex_query": "%\(query)%", "int_query": Int(query) ?? -1]
            )
            let (data, _) = try await URLSession.shared.data(for: request)
            return try data.decodeGraphQL()
        } catch {
            print("Error searching pokemon: \(error)")
            return PokemonListModel(pokemon: [])
        }
    }
    
    func getPokemon(id: Int) async -> PokemonDetailsModel? {
        do {
            let request = try URLRequest.graphQL(
                url: graphQLURL,
                queryFilename: "PokemonDetailsQuery",
                variables: ["pokemon_id": id]
            )
            let (data, _) = try await URLSession.shared.data(for: request)
            return try data.decodeGraphQL()
        } catch {
            print("Error fetching pokemon details: \(error)")
            return nil
        }
    }
}
