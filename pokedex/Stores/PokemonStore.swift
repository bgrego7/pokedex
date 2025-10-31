//
//  PokemonStore.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import Foundation

@Observable
class PokemonStore {
    private var httpClient: any HTTPClientProtocol
    
    init(httpClient: any HTTPClientProtocol) {
        self.httpClient = httpClient
    }
    
    func getPokemonList(limit: Int, offset: Int) async -> PokemonListModel {
        await httpClient.getPokemonList(limit: limit, offset: offset)
    }
    
    func searchPokemon(query: String) async -> PokemonListModel {
        await httpClient.searchPokemon(query: query)
    }
    
    func getPokemon(id: Int) async -> PokemonDetailsModel? {
        return await httpClient.getPokemon(id: id)
    }
}
