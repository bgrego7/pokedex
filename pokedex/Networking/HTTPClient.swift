//
//  HTTPClient.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import Foundation

class HTTPClient {
    let baseUrl = URL(string: "https://pokeapi.co/api/v2/")!
    
    func getPokemon() async -> [PokemonResource] {
        var url = baseUrl.appending(path: "pokemon")
        url.append(queryItems: [URLQueryItem(name: "limit", value: "2")])
        
        let request = URLRequest(url: url)
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let resources: [NamedAPIResource] = try data.decodeJson()
            return resources.map(PokemonResource.init(resource:))
        } catch {
            print("Error fetching pokemon: \(error)")
            return []
        }
    }
    
    func getPokemon(url: String) async -> Pokemon? {
        guard let url = URL(string: url) else { return nil }
        
        do {
            let (data, _) = try await URLSession.shared.data(for: URLRequest(url: url))
            return try data.decodeJson()
        } catch {
            print("Error fetching pokemon: \(error)")
            return nil
        }
    }
}
