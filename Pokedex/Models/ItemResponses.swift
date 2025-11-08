//
//  ItemResponses.swift
//  Pokedex
//
//  Created by Branimir Gregov on 09.11.2025..
//

import Foundation

struct ItemListResponse: Decodable {
    let item: [Item]
    
    struct Item: Codable, Identifiable {
        struct ItemName: Codable { let name: String }
        
        struct ItemCategory: Codable {
            struct CategoryName: Codable { let name: String }
            let id: Int
            let categoryNames: [CategoryName]
            
            enum CodingKeys: String, CodingKey {
                case id
                case categoryNames = "itemcategorynames"
            }
        }
        
        struct ItemEffectText: Codable {
            let shortEffect: String
            
            enum CodingKeys: String, CodingKey {
                case shortEffect = "short_effect"
            }
        }
        
        struct ItemSprites: Codable {
            let primary: String?
        }
        
        let id: Int
        let names: [ItemName]
        let category: ItemCategory?
        let effectTexts: [ItemEffectText]?
        let sprites: [ItemSprites]
        
        enum CodingKeys: String, CodingKey {
            case id
            case names = "itemnames"
            case category = "itemcategory"
            case effectTexts = "itemeffecttexts"
            case sprites = "itemsprites"
        }
    }
}

struct ItemDetailsResponse: Decodable {
    let item: [Item]
    
    struct Item: Codable, Identifiable {
        struct ItemName: Codable { let name: String }
        
        struct ItemCategory: Codable {
            struct CategoryName: Codable { let name: String }
            let id: Int
            let categoryNames: [CategoryName]
            
            enum CodingKeys: String, CodingKey {
                case id
                case categoryNames = "itemcategorynames"
            }
        }
        
        struct ItemEffectText: Codable {
            let effect: String
            let shortEffect: String
            
            enum CodingKeys: String, CodingKey {
                case effect
                case shortEffect = "short_effect"
            }
        }
        
        struct ItemSprites: Codable {
            let image: String?
            
            enum CodingKeys: String, CodingKey {
                case image = "sprites"
            }
        }
        
        let id: Int
        let names: [ItemName]
        let category: ItemCategory?
        let effectTexts: [ItemEffectText]?
        let sprites: [ItemSprites]
        
        enum CodingKeys: String, CodingKey {
            case id
            case names = "itemnames"
            case category = "itemcategory"
            case effectTexts = "itemeffecttexts"
            case sprites = "itemsprites"
        }
    }
}
