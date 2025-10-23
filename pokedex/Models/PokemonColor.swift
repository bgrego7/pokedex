//
//  PokemonColor.swift
//  pokedex
//
//  Created by Branimir Gregov on 22.10.2025..
//

import Foundation
import SwiftUI

enum PokemonColor: Int {
    case black = 1
    case blue
    case brown
    case gray
    case green
    case pink
    case purple
    case red
    case white
    case yellow
    
    var color: Color {
        return switch self {
        case .black: .black
        case .blue: .blue
        case .brown: .brown
        case .gray: .gray
        case .green: .green
        case .pink: .pink
        case .purple: .purple
        case .red: .red
        case .white: .white
        case .yellow: .yellow
        @unknown default: .gray
        }
    }
}

