//
//  FilterChip.swift
//  pokedex
//
//  Created by Branimir Gregov on 16.10.2025..
//

import SwiftUI

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .foregroundStyle(isSelected ? color : Color.primary)
                .background(
                    Capsule()
                        .fill(isSelected ? color.opacity(0.2) : Color(.systemGray6))
                )
                .overlay(
                    Capsule()
                        .stroke(isSelected ? color : Color(.systemGray5), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    FilterChip(title: "Test", isSelected: false, color: .green, action: {})
}
