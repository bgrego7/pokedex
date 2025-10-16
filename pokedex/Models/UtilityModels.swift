//
//  UtilityModels.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import Foundation

struct NamedAPIResource: Codable {
    let name: String
    let url: String
}

struct VersionGameIndex: Codable {
    let gameIndex: Int
    let version: NamedAPIResource
}
