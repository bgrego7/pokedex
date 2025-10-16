//
//  PokemonCard.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import SwiftUI

struct PokemonCard: View {
    let pokemon: PokemonResource
    
    var body: some View {
        let _ = Self._printChanges()
        
        AsyncImage(url: pokemon.imageUrl) { image in
            let averageColor = image.image?.averageColor(sampleSize: CGSize(width: 96, height: 96))
            let gradientColors: [Color] = if let averageColor {
                [
                    averageColor.exposureAdjust(2),
                    averageColor.exposureAdjust(0.5),
                ]
            } else {
                [Color(.systemGray4), Color(.systemGray2)]
            }
            VStack(spacing: 4) {
                Text(pokemon.numberText)
                    .font(.caption.weight(.semibold))
                    .shadow(radius: 5)
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                ZStack {
                    Circle()
                        .fill(averageColor?.exposureAdjust(10) ?? Color(.systemGray3))
                        .frame(width: 72, height: 72)
                    
                    if let image = image.image {
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(width: 96, height: 96)
                    } else {
                        ProgressView()
                            .frame(width: 96, height: 96)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                
                Text(pokemon.name.capitalized)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white)
            }
            .padding()
            .frame(maxWidth: .infinity, minHeight: 160)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: gradientColors,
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
}

#Preview {
    PokemonCard(pokemon: .preview)
}
