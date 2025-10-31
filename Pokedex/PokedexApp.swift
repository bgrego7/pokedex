//
//  PokedexApp.swift
//  pokedex
//
//  Created by Branimir Gregov on 15.10.2025..
//

import SwiftUI
import SwiftData

@main
struct PokedexApp: App {
    private let modelContainer = PokemonCache.makeContainer()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }
}
