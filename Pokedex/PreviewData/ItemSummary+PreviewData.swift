//
//  ItemSummary+PreviewData.swift
//  Pokedex
//
//  Created by Branimir Gregov on 08.11.2025..
//

import Foundation

extension ItemSummary {
    static var preview: Self {
        ItemSummary(
            id: 2,
            name: "Ultra Ball",
            category: Category(id: 34, name: "Standard Balls"),
            shortEffect: "Tries to catch a wild Pokémon.  Success rate is 2×.",
            imageUrl: URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/items/ultra-ball.png")
        )
    }
}
