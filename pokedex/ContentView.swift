//
//  ContentView.swift
//  pokedex
//
//  Created by Branimir Gregov on 15.10.2025..
//

import Foundation
import SwiftUI

struct ContentView: View {
    @State private var pokemonStore = ContentView.makePokemonStore()
    var body: some View {
        PokeDexOverlay {
            NavigationStack {
                PokemonListScreen()
            }
            .environment(pokemonStore)
        }
    }
}

private extension ContentView {
    static func makePokemonStore() -> PokemonStore {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("--use-preview-http-client") {
            return PokemonStore(httpClient: PreviewHTTPClient())
        }
        
        return PokemonStore(httpClient: HTTPClient())
    }
}

#Preview {
    ContentView()
}
