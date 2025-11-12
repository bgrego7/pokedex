//
//  ItemDetails.swift
//  Pokedex
//
//  Created by Branimir Gregov on 08.11.2025..
//

import Foundation

struct ItemDetails: Identifiable, Equatable {
    let id: Int
    let name: String
    let category: ItemSummary.Category?
    let shortEffect: String?
    let effect: String?
    let imageUrl: URL?
    
    var displayName: String {
        if !name.isEmpty { return name }
        return "Item #\(id)"
    }
    
    var effectDescription: String {
        effect ?? shortEffect ?? "No description available yet."
    }
}

extension ItemDetails {
    init(dto: ItemDetailsResponse.Item) {
        if let categoryID = dto.category?.id, let categoryName = dto.category?.categoryNames.first?.name {
            self.category = ItemSummary.Category(id: categoryID, name: categoryName)
        } else {
            self.category = nil
        }
        
        self.id = dto.id
        self.name = dto.names.first?.name ?? ""
        self.shortEffect = dto.effectTexts?.first?.shortEffect
        self.effect = dto.effectTexts?.first?.effect
        self.imageUrl = dto.sprites.first?.image.flatMap(URL.init(string:))
    }
}
