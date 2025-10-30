//
//  ContentView.swift
//  pokedex
//
//  Created by Branimir Gregov on 15.10.2025..
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var pokemonStore = PokemonStore(httpClient: HTTPClient())
    var body: some View {
        PokeDexOverlay {
            NavigationStack {
                PokemonListScreen()
            }
            .environment(pokemonStore)
        }
    }
}

#Preview {
    ContentView()
}
