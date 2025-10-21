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
    
    func getPokemon() async -> [PokemonModel] {
        return await httpClient.getPokemon()
    }
    
    func getPokemon(id: Int) async -> PokemonDetailsModel? {
        return await httpClient.getPokemon(id: id)
    }
}
