//
//  PokeDexOverlay.swift
//  pokedex
//
//  Created by Branimir Gregov on 23.10.2025..
//

import SwiftUI

struct PokeDexOverlay<Content: View>: View {
    @State private var isAnimating = false
    
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                header(proxy: proxy)
                
                window(proxy: proxy)
            }
        }
        .onAppear { isAnimating = true }
    }
}

// MARK: - View builders -
private extension PokeDexOverlay {
    @ViewBuilder func header(proxy: GeometryProxy) -> some View {
        Color.idPrimary.ignoresSafeArea()
        
        Circle().fill(Color.white)
            .overlay {
                Circle().fill(
                    RadialGradient(
                        colors: [
                            Color.idSecondary.exposureAdjust(6.5),
                            Color.idSecondary.exposureAdjust(1.2),
                            Color.idSecondary.exposureAdjust(0.2),
                            Color.idSecondary.exposureAdjust(-0.2),
                        ],
                        center: UnitPoint(x: 0.3, y: 0.25),
                        startRadius: 2,
                        endRadius: 20
                    )
                )
                .padding(4)
            }
            .frame(width: 64, height: 64)
            .shadow(radius: 4)
            .position(x: 48, y: 32)
        
        Circle().fill(Color.red)
            .frame(width: 16, height: 16)
            .shadow(color: .black, radius: 2)
            .position(x: 110, y: 10)
        
        Circle().fill(Color.yellow)
            .frame(width: 16, height: 16)
            .shadow(color: .black, radius: 2)
            .position(x: 135, y: 10)
        
        Circle().fill(Color.green)
            .frame(width: 16, height: 16)
            .shadow(color: .black, radius: 2)
            .position(x: 160, y: 10)
        
        Path { path in
            path.move(to: CGPoint(x: 0, y: 80))
            path.addLine(to: CGPoint(x: 128, y: 80))
            path.addLine(to: CGPoint(x: 180, y: 40))
            path.addLine(to: CGPoint(x: proxy.size.width, y: 40))
        }
        .stroke(.black, lineWidth: 3)
        .shadow(color: .black, radius: 4, x: 0, y: 3)
    }
    
    @ViewBuilder func window(proxy: GeometryProxy) -> some View {
        let startPoint = CGPoint(x: 20, y: 100)
        let endPoint = CGPoint(x: proxy.size.width - 20, y: proxy.size.height - 20)
        let cornerSize = CGSize(width: 24, height: 24)
        
        Path { path in
            path.addLines([
                CGPoint(x: startPoint.x, y: startPoint.y),
                CGPoint(x: startPoint.x, y: endPoint.y - cornerSize.height),
                CGPoint(x: startPoint.x + cornerSize.width, y: endPoint.y),
                CGPoint(x: endPoint.x, y: endPoint.y),
                CGPoint(x: endPoint.x, y: startPoint.y),
            ])
            path.closeSubpath()
            
        }
        .fill(Color(white: 0.82))
        .stroke(.black, lineWidth: 1)
        .shadow(radius: 8)
        
        let contentStartPoint = CGPoint(x: startPoint.x + 24, y: startPoint.y + 24)
        let contentEndPoint = CGPoint(x: endPoint.x - 24, y: endPoint.y - 36)
        let contentBorderWidth: CGFloat = 3
        
        // Main content window
        Path { path in
            path.addLines([
                contentStartPoint,
                CGPoint(x: contentStartPoint.x, y: contentEndPoint.y),
                contentEndPoint,
                CGPoint(x: contentEndPoint.x, y: contentStartPoint.y),
            ])
            path.closeSubpath()
            
        }
        .fill(.white)
        .stroke(.black, lineWidth: contentBorderWidth)
        
        Circle().fill(
            isAnimating
                ? Color.idPrimary.exposureAdjust(-0.8)
                : Color.idPrimary.exposureAdjust(4)
        )
        .animation(.easeInOut(duration: 1).repeatForever(), value: isAnimating)
        .frame(width: 16, height: 16)
        .position(x: startPoint.x + 36, y: endPoint.y - 16)
        .shadow(radius: 2)
        
        let circleXOffsets: [CGFloat] = [-20, 20]
        ForEach(Array(zip(circleXOffsets, circleXOffsets.indices)), id: \.1) { offset, _ in
            Circle().fill(Color.idPrimary)
                .stroke(Color.black, lineWidth: 0.5)
                .frame(width: 8, height: 8)
                .position(x: (startPoint.x + endPoint.x) / 2 + offset, y: startPoint.y + 10)
        }
        
        let lineYOffsets: [CGFloat] = [-8, 0, 8]
        ForEach(Array(zip(lineYOffsets, lineYOffsets.indices)), id: \.1) { offset, _ in
            Capsule().fill(Color.black)
                .frame(width: 64, height: 3)
                .position(x: endPoint.x - 56, y: endPoint.y - 18 + offset)
        }
        
        content
            .padding(contentBorderWidth / 2)
            .frame(
                width: max(10, contentEndPoint.x - contentStartPoint.x),
                height: max(10, contentEndPoint.y - contentStartPoint.y)
            )
            .position(
                x: (contentStartPoint.x + contentEndPoint.x) / 2,
                y: (contentStartPoint.y + contentEndPoint.y) / 2
            )
    }
}

#Preview {
    PokeDexOverlay {
        Text("Hello World!")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.yellow)
    }
}
