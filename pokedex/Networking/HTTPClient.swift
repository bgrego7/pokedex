//
//  HTTPClient.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import Foundation

final class HTTPClient: HTTPClientProtocol {
    let graphQLURL: URL = URL(string: "https://graphql.pokeapi.co/v1beta2")!
    
    func getPokemonList() async -> PokemonListModel {
        do {
            let request = try URLRequest.graphQL(
                url: graphQLURL,
                queryFilename: "PokemonListQuery",
                variables: ["limit": 10, "offset": 0]
            )
            let (data, _) = try await URLSession.shared.data(for: request)
            return try data.decodeGraphQL()
        } catch {
            print("Error fetching pokemon list: \(error)")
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
