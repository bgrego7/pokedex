//
//  PersistenceContainer.swift
//  Pokedex
//
//  Created by Branimir Gregov on 08.11.2025..
//

import Foundation
import SwiftData

final class PersistenceContainer {
    static let schema = Schema([
        CachedPokemonSummary.self,
        CachedPokemonListPage.self,
        CachedPokemonDetails.self,
        CachedItemSummary.self,
        CachedItemListPage.self,
        CachedItemDetails.self,
    ])
    
    static func makeContainer(isStoredInMemoryOnly: Bool = false) -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: isStoredInMemoryOnly)
        do {
            return try ModelContainer(
                for: schema,
                configurations: [configuration]
            )
        } catch {
            fatalError("Unable to create ModelContainer: \(error)")
        }
    }
}
