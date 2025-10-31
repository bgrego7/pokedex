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
            VStack(spacing: 4) {
                Text(pokemon.numberText)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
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
                    } else if image.error != nil {
                        Image(systemName: "exclamationmark.circle")
                            .resizable()
                            .scaledToFit()
                    } else {
                        ProgressView()
                    }
                }
                .padding(4)
                .offset(y: -4)
                
                Text(pokemon.name.capitalized)
                    .font(.body.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(.white)
            }
            .padding()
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
            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 6)
            .frame(height: 180)
        }
    }
}

#Preview {
    PokemonCard(pokemon: .preview)
}
