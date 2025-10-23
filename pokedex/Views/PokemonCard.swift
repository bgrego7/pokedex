//
//  PokemonCard.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import SwiftUI

struct PokemonCard: View {
    let pokemon: PokemonListModel.Element
    
    var body: some View {
        let _ = Self._printChanges()
        
        AsyncImage(url: pokemon.imageUrl) { image in
            let averageColor: Color? = pokemon.cardColor //image.image?.averageColor()
            let gradientColors: [Color] = if let averageColor {
                [
                    averageColor.exposureAdjust(0.65),
                    averageColor.exposureAdjust(0.1),
                    averageColor.exposureAdjust(-0.2),
                ]
            } else {
                [Color(.systemGray4), Color(.systemGray2)]
            }
            VStack(spacing: 0) {
                Text(pokemon.numberText)
                    .font(.subheadline.weight(.semibold))
                    .shadow(radius: 5)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                ZStack {
                    GeometryReader { proxy in
                        VStack {
                            Spacer()
                            
                            Ellipse()
                                .fill(Color.gray)
                                .frame(
                                    width: proxy.size.width,
                                    height: proxy.size.height / 4,
                                )
                                .shadow(radius: 8)
                                .offset(y: 5)
                        }
                    }
                    
                    if let image = image.image {
                        image
                            .resizable()
                            .scaledToFit()
                    } else {
                        ProgressView()
                    }
                }
                .frame(width: 100, height: 100)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .offset(x: -5, y: -10)
                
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
