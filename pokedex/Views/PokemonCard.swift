//
//  PokemonCard.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import SwiftUI

struct PokemonCard: View {
    let pokemon: Pokemon
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(pokemon.numberText)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.7))
            
            HStack {
                Spacer()
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.2))
                        .frame(width: 72, height: 72)
                    
                    Text(pokemon.initials)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
            
            Text(pokemon.name)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
            
            HStack {
                ForEach(pokemon.types) { type in
                    Text(type.displayName)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.white.opacity(0.25), in: Capsule())
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 160, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: pokemon.accentColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(.white.opacity(0.08))
        )
        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 6)
    }
}

#Preview {
    PokemonCard(pokemon: .preview)
}
