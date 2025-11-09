//
//  ItemCard.swift
//  Pokedex
//
//  Created by Branimir Gregov on 08.11.2025..
//

import Foundation
import SwiftUI

struct ItemCard: View {
    let item: ItemSummary
    
    var body: some View {
        VStack(spacing: 8) {
            Text(item.displayName)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .font(.headline)
                .foregroundStyle(.primary)
            
            AsyncImage(url: item.imageUrl) { image in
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
            .frame(width: 50, height: 50)
            
            if let category = item.category {
                Text(category.name)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .font(.caption.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .foregroundStyle(category.badgeColor)
                    .background(
                        Capsule()
                            .fill(category.badgeColor.opacity(0.15))
                            .stroke(category.badgeColor.opacity(0.3), lineWidth: 1)
                    )
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.black.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    ItemCard(item: .preview)
}
