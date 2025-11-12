//
//  ItemSummary.swift
//  Pokedex
//
//  Created by Branimir Gregov on 08.11.2025..
//

import Foundation
import SwiftUI

struct ItemSummary: Identifiable, Equatable {
    struct Category: Identifiable, Hashable {
        let id: Int
        let name: String
        
        var badgeColor: Color {
            CategoryColorPalette.color(for: id)
        }
    }
    
    let id: Int
    let name: String
    let category: Category?
    let shortEffect: String?
    let imageUrl: URL?
    
    var displayName: String {
        if !name.isEmpty { return name }
        return "Item #\(id)"
    }
    
    var effectDescription: String {
        shortEffect ?? "No description available yet."
    }
}

extension ItemSummary {
    init(dto: ItemListResponse.Item) {
        if let categoryID = dto.category?.id, let categoryName = dto.category?.categoryNames.first?.name {
            self.category = Category(id: categoryID, name: categoryName)
        } else {
            self.category = nil
        }
        self.id = dto.id
        self.name = dto.names.first?.name ?? ""
        self.shortEffect = dto.effectTexts?.first?.shortEffect
        self.imageUrl = dto.sprites.first?.primary.flatMap(URL.init(string:))
    }
}

private enum CategoryColorPalette {
    static let colors: [Color] = [
        .pink, .orange, .yellow, .green, .mint, .teal, .blue, .indigo, .purple
    ]
    
    static func color(for identifier: Int) -> Color {
        let index = abs(identifier) % colors.count
        return colors[index]
    }
}
