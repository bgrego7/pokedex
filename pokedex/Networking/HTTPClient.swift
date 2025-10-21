//
//  HTTPClient.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import Foundation

final class HTTPClient: HTTPClientProtocol {
    let baseUrl = URL(string: "https://pokeapi.co/api/v2/")!
    
    func getPokemon() async -> [PokemonModel] {
        var url = baseUrl.appending(path: "pokemon")
        url.append(queryItems: [URLQueryItem(name: "limit", value: "2")])
        
        let request = URLRequest(url: url)
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let resources: [NamedAPIResource] = try data.decodeJson()
            return resources.map(PokemonModel.init(resource:))
        } catch {
            print("Error fetching pokemon: \(error)")
            return []
        }
    }
    
    func getPokemon(id: Int) async -> PokemonDetailsModel? {
        var url = baseUrl.appending(path: "pokemon/\(id)")
        
        do {
            let (data, _) = try await URLSession.shared.data(for: URLRequest(url: url))
            return try data.decodeJson()
        } catch {
            print("Error fetching pokemon: \(error)")
            return nil
        }
    }
}
