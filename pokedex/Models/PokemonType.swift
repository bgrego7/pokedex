//
//  PokemonType.swift
//  pokedex
//
//  Created by Branimir Gregov on 23.10.2025..
//

import Foundation
import SwiftUI

enum PokemonType: Int {
    case normal = 1
    case fighting = 2
    case flying = 3
    case poison = 4
    case ground = 5
    case rock = 6
    case bug = 7
    case ghost = 8
    case steel = 9
    case fire = 10
    case water = 11
    case grass = 12
    case electric = 13
    case psychic = 14
    case ice = 15
    case dragon = 16
    case dark = 17
    case fairy = 18
    case stellar = 19

    case unknown = 10001
    case shadow = 10002
}

extension PokemonType {
    var color: Color {
        return switch self {
        case .normal: .normal
        case .fighting: .fighting
        case .flying: .flying
        case .poison: .poison
        case .ground: .ground
        case .rock: .rock
        case .bug: .bug
        case .ghost: .ghost
        case .steel: .steel
        case .fire: .fire
        case .water: .water
        case .grass: .grass
        case .electric: .electric
        case .psychic: .psychic
        case .ice: .ice
        case .dragon: .dragon
        case .dark: .dark
        case .fairy: .fairy
        default: .gray
        }
    }
    
    var displayName: String {
        String(describing: self).capitalized
    }
}
