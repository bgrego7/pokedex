//
//  SwiftUIPlayground.swift
//  pokedex
//
//  Created by Branimir Gregov on 22.10.2025..
//

import SwiftUI

#Preview {
    GeometryReader { proxy in
        Path { path in
            path.move(to: CGPoint(x: 0, y: 80))
            path.addLine(to: CGPoint(x: 128, y: 80))
            path.addLine(to: CGPoint(x: 180, y: 40))
            path.addLine(to: CGPoint(x: proxy.size.width, y: 40))
        }
        .stroke(.black, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        .shadow(color: .black, radius: 4, x: 0, y: 3)
    }
}
