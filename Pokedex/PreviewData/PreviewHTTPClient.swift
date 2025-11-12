//
//  PreviewHTTPClient.swift
//  pokedex
//
//  Created by Branimir Gregov on 18.10.2025..
//

import Foundation

struct PreviewHTTPClient: HTTPClientProtocol {
    private let primaryImageUrl: String = "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/home/"
    private let fallbackImageUrl: String = "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/"
    private let itemImageUrl: String = "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/items/"
    
    func getPokemonList(limit: Int, offset: Int) async throws -> PokemonListResponse {
        let page = Array(allPokemon.dropFirst(offset).prefix(limit))
        return PokemonListResponse(pokemon: page)
    }

    func searchPokemon(query: String) async throws -> PokemonListResponse {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else { return PokemonListResponse(pokemon: []) }
        
        let normalizedQuery = trimmedQuery.lowercased()
        let results = allPokemon.filter { entry in
            Int(normalizedQuery) == nil && entry.name.lowercased().contains(normalizedQuery) ||
            entry.id == Int(normalizedQuery) ||
            entry.pokemonTypes.contains(where: { PokemonType(rawValue: $0.typeId).flatMap { String(describing: $0) }?.contains(normalizedQuery) ?? false })
        }
        
        return PokemonListResponse(pokemon: results)
    }

    func getPokemonDetails(id: Int) async throws -> PokemonDetailsResponse? {
        PokemonDetailsResponse.preview
    }
    
    func getItemList(limit: Int, offset: Int) async throws -> ItemListResponse {
        let page = Array(allItemSummaries.dropFirst(offset).prefix(limit))
        return ItemListResponse(item: page)
    }
    
    func searchItems(query: String) async throws -> ItemListResponse {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return ItemListResponse(item: []) }
        
        let normalizedQuery = trimmed.lowercased()
        let numericQuery = Int(trimmed)
        
        let results = allItemSummaries.filter { element in
            if let numericQuery, element.id == numericQuery {
                return true
            }
            
            let nameMatches = element.names.first?.name.lowercased().contains(normalizedQuery) ?? false
            let categoryMatches = element.category?.categoryNames.contains(where: { name in
                name.name.lowercased().contains(normalizedQuery)
            }) ?? false
            let effectMatches = element.effectTexts?.contains(where: {
                $0.shortEffect.lowercased().contains(normalizedQuery)
            }) ?? false
            return nameMatches || categoryMatches || effectMatches
        }
        
        return ItemListResponse(item: results)
    }
    
    func getItemDetails(id: Int) async throws -> ItemDetailsResponse? {
        guard let details = allItemDetails.first(where: { $0.id == id }) else {
            return nil
        }
        return ItemDetailsResponse(item: [details])
    }

    private var allPokemon: [PokemonListResponse.Element] {
        let highlighted: [Int: PokemonListResponse.Element] = [
            1: PokemonListResponse.Element(
                id: 1,
                name: "bulbasaur",
                pokemonTypes: [PokemonType.grass, .poison].map { PokemonListResponse.Element.PokemonType(typeId: $0.rawValue) },
                sprites: [
                    PokemonListResponse.Element.PokemonSprites(
                        primary: primaryImageUrl + "1.png",
                        fallback: fallbackImageUrl + "1.png"
                    )
                ]
            ),
            4: PokemonListResponse.Element(
                id: 4,
                name: "charmander",
                pokemonTypes: [PokemonType.fire].map { PokemonListResponse.Element.PokemonType(typeId: $0.rawValue) },
                sprites: [
                    PokemonListResponse.Element.PokemonSprites(
                        primary: primaryImageUrl + "4.png",
                        fallback: fallbackImageUrl + "4.png"
                    )
                ]
            ),
            7: PokemonListResponse.Element(
                id: 7,
                name: "squirtle",
                pokemonTypes: [PokemonType.water].map { PokemonListResponse.Element.PokemonType(typeId: $0.rawValue) },
                sprites: [
                    PokemonListResponse.Element.PokemonSprites(
                        primary: primaryImageUrl + "7.png",
                        fallback: fallbackImageUrl + "7.png"
                    )
                ]
            ),
            25: PokemonListResponse.Element(
                id: 25,
                name: "pikachu",
                pokemonTypes: [PokemonType.electric].map { PokemonListResponse.Element.PokemonType(typeId: $0.rawValue) },
                sprites: [
                    PokemonListResponse.Element.PokemonSprites(
                        primary: primaryImageUrl + "25.png",
                        fallback: fallbackImageUrl + "25.png"
                    )
                ]
            ),
        ]
        
        return (1...60).map { id in
            if let preset = highlighted[id] {
                return preset
            }
            
            let fallbackType = PokemonType(rawValue: ((id - 1) % 18) + 1) ?? .normal
            
            return PokemonListResponse.Element(
                id: id,
                name: "preview-\(id)",
                pokemonTypes: [
                    .init(typeId: fallbackType.rawValue)
                ],
                sprites: [
                    .init(
                        primary: primaryImageUrl + "\(id).png",
                        fallback: fallbackImageUrl + "\(id).png"
                    )
                ]
            )
        }
    }
    
    private var previewItemsData: [PreviewItemData] {
        [
            .init(
                id: 1,
                name: "Master Ball",
                categoryId: 34,
                categoryName: "Standard balls",
                shortEffect: "Catches a wild Pokémon every time.",
                effect: "The best Ball with the ultimate level of performance. It will catch any wild Pokémon without fail.",
                imageName: "master-ball.png"
            ),
            .init(
                id: 2,
                name: "Ultra Ball",
                categoryId: 34,
                categoryName: "Standard balls",
                shortEffect: "Tries to catch a wild Pokémon. Success rate is 2×.",
                effect: "An ultra-high-performance Poké Ball that provides a higher success rate for catching wild Pokémon than a Great Ball.",
                imageName: "ultra-ball.png"
            ),
            .init(
                id: 3,
                name: "Great Ball",
                categoryId: 34,
                categoryName: "Standard balls",
                shortEffect: "Tries to catch a wild Pokémon. Success rate is 1.5×.",
                effect: "A good, high-performance Poké Ball that provides a higher success rate for catching wild Pokémon than a standard Poké Ball.",
                imageName: "great-ball.png"
            ),
            .init(
                id: 4,
                name: "Poké Ball",
                categoryId: 34,
                categoryName: "Standard balls",
                shortEffect: "Tries to catch a wild Pokémon.",
                effect: "A device for catching wild Pokémon. It’s thrown like a ball at a Pokémon, comfortably encapsulating its target.",
                imageName: "poke-ball.png"
            )
        ]
    }
    
    private var allItemSummaries: [ItemListResponse.Item] {
        previewItemsData.map { item in
            ItemListResponse.Item(
                id: item.id,
                names: [.init(name: item.name)],
                category: .init(
                    id: item.categoryId,
                    categoryNames: [.init(name: item.categoryName)]
                ),
                effectTexts: [.init(shortEffect: item.shortEffect)],
                sprites: [.init(primary: itemImageUrl + item.imageName)]
            )
        }
    }
    
    private var allItemDetails: [ItemDetailsResponse.Item] {
        previewItemsData.map { item in
            ItemDetailsResponse.Item(
                id: item.id,
                names: [.init(name: item.name)],
                category: .init(
                    id: item.categoryId,
                    categoryNames: [.init(name: item.categoryName)]
                ),
                effectTexts: [
                    .init(
                        effect: item.effect,
                        shortEffect: item.shortEffect
                    )
                ],
                sprites: [.init(image: itemImageUrl + item.imageName)]
            )
        }
    }
}

private struct PreviewItemData {
    let id: Int
    let name: String
    let categoryId: Int
    let categoryName: String
    let shortEffect: String
    let effect: String
    let imageName: String
}
