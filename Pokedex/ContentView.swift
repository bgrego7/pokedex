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
    @State private var appTabRouter: AppTabRouter = AppTabRouter()
    @State private var pokemonRouter: AppRouter = AppRouter()
    @State private var itemsRouter: AppRouter = AppRouter()
    @State private var searchRouter: AppRouter = AppRouter()

    @State private var httpClient: any HTTPClientProtocol = {
        let arguments = ProcessInfo.processInfo.arguments
        let isRunningUnitTests = ProcessInfo.processInfo.environment.keys.contains("XCTestSessionIdentifier")
        return if isRunningUnitTests || arguments.contains("--use-preview-http-client") {
            PreviewHTTPClient()
        } else {
            HTTPClient()
        }
    }()
    
    var body: some View {
        TabView(selection: $appTabRouter.selectedTab) {
            Tab("Pokemon", image: "pokemonTabIcon", value: AppTab.pokemon) {
                PokeDexOverlay {
                    NavigationStack(path: $pokemonRouter.path) {
                        AppRoute.destination(for: .pokemonList)
                            .navigationDestination(for: AppRoute.self, destination: AppRoute.destination(for:))
                    }
                    .environment(pokemonRouter)
                }
            }
            
            Tab("Items", image: "itemsTabIcon", value: AppTab.items) {
                PokeDexOverlay {
                    NavigationStack(path: $itemsRouter.path) {
                        AppRoute.destination(for: .itemList)
                            .navigationDestination(for: AppRoute.self, destination: AppRoute.destination(for:))
                    }
                    .environment(itemsRouter)
                }
            }
            
            Tab("Search", systemImage: "magnifyingglass", value: AppTab.search, role: .search) {
                PokeDexOverlay {
                    NavigationStack(path: $searchRouter.path) {
                        AppRoute.destination(for: .search)
                            .navigationDestination(for: AppRoute.self, destination: AppRoute.destination(for:))
                    }
                    .environment(searchRouter)
                }
            }
        }
        .environment(PokemonStore(httpClient: httpClient, modelContext: modelContext))
        .environment(ItemStore(httpClient: httpClient, modelContext: modelContext))
    }
    
    @Environment(\.modelContext) private var modelContext
}

#Preview {
    let container = PersistenceContainer.makeContainer(isStoredInMemoryOnly: true)
    
    return ContentView()
        .modelContainer(container)
}
