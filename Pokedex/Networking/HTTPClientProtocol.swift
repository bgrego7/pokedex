//
//  HTTPClientProtocol.swift
//  pokedex
//
//  Created by Branimir Gregov on 18.10.2025..
//

import Foundation

protocol HTTPClientProtocol {
    func getPokemonList(limit: Int, offset: Int) async throws -> PokemonListModel
    func searchPokemon(query: String) async throws -> PokemonListModel
    func getPokemon(id: Int) async throws -> PokemonDetailsModel?
}
