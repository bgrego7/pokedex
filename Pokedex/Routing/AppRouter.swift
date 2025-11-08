//
//  AppRouter.swift
//  Pokedex
//
//  Created by Branimir Gregov on 04.11.2025..
//

import Foundation
import SwiftUI

enum AppRoute: Hashable {
    case pokemonList
    case pokemonDetails(id: Int)
    case itemList
    case itemDetails(id: Int)
    case search
    
    @ViewBuilder static func destination(for route: Self) -> some View {
        switch route {
        case .pokemonList: PokemonListScreen()
        case let .pokemonDetails(id): PokemonDetailsScreen(pokemonId: id)
        case .itemList: ItemListScreen()
        // TODO: ItemDetailsScreen
//        case let .itemDetails(id): ItemDetailsScreen(itemId: id)
        case let .itemDetails(id): Text("Item \(id)")
        // TODO: Search
        case .search: Text("Search").searchable(text: .constant("TODO: Replace me!"), prompt: "Search name, # or type")
        }
    }
}

@Observable
class AppRouter {
    var path: [AppRoute] = []
    
    func push(_ route: AppRoute) {
        path.append(route)
    }
    
    func dismiss() {
        path.removeLast()
    }
}
