//
//  ContentView.swift
//  pokedex
//
//  Created by Branimir Gregov on 15.10.2025..
//

import Foundation
import SwiftData
import SwiftUI

struct ContentView: View {
    var body: some View {
        PokeDexOverlay {
            NavigationStack {
                PokemonListScreen()
            }
            .environment(ContentView.makePokemonStore(modelContext: modelContext))
        }
    }
    
    @Environment(\.modelContext) private var modelContext
}

private extension ContentView {
    static func makePokemonStore(modelContext: ModelContext) -> PokemonStore {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("--use-preview-http-client") {
            return PokemonStore(
                httpClient: PreviewHTTPClient(),
                modelContext: modelContext
            )
        }
        
        return PokemonStore(
            httpClient: HTTPClient(),
            modelContext: modelContext
        )
    }
}

#Preview {
    let container = PokemonCache.makeContainer(isStoredInMemoryOnly: true)
    
    return ContentView()
        .modelContainer(container)
}
