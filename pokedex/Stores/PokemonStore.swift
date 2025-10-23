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
    
    func getPokemonList() async -> PokemonListModel {
        return await httpClient.getPokemonList()
    }
    
    func getPokemon(id: Int) async -> PokemonDetailsModel? {
        return await httpClient.getPokemon(id: id)
    }
}
