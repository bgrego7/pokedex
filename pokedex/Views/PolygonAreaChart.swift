//
//  PolygonAreaChart.swift
//  pokedex
//
//  Created by Branimir Gregov on 27.10.2025..
//

import SwiftUI

struct PolygonAreaChart: View {
    struct Element {
        let name: String
        let value: Int
        let ratioOfMax: Double
    }
    let elements: [Element]
    
    var body: some View {
        GeometryReader { proxy in
            let labelSize = CGSize(width: 80, height: 60)
            let areaSize = CGSize(
                width: proxy.size.width - labelSize.width * 2,
                height: proxy.size.height - labelSize.height * 2
            )
            let areaRect = CGRect(
                origin: CGPoint(x: labelSize.width, y: labelSize.height),
                size: areaSize
            )
            let areaCenter = CGPoint(x: areaRect.midX, y: areaRect.midY)
            let edgePoints = points(
                for: areaRect,
                ratios: Array(repeating: 1.0, count: elements.count)
            )
            
            // filled area
            Path { path in
                let points = points(for: areaRect, ratios: elements.map(\.ratioOfMax))
                
                path.addLines(points)
                path.closeSubpath()
            }
            .fill(Color.blue.opacity(0.5))
            
            // edges
            Path { path in
                path.addLines(edgePoints)
                path.closeSubpath()
            }
            .stroke(lineWidth: 1)
            
            // inner lines
            Path { path in
                for point in edgePoints {
                    path.move(to: areaCenter)
                    path.addLine(to: point)
                }
            }
            .stroke(Color.black.opacity(0.2), lineWidth: 1)
            
            // labels
            let labelsData = Array(zip(elements, edgePoints))
            ForEach(Array(zip(labelsData.indices, labelsData)), id: \.0) { idx, elem in
                let anchor: UnitPoint = anchor(for: idx)
                
                VStack(spacing: 0) {
                    Text(elem.0.name)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                    Text(elem.0.value.formatted(.number))
                }
//                .background(Color.green.opacity(0.2))
                .position(
                    x: elem.1.x - (anchor.x - 0.5) * labelSize.width,
                    y: elem.1.y - (anchor.y - 0.5) * labelSize.height
                )
                .frame(maxWidth: labelSize.width, maxHeight: labelSize.height)
            }
        }
        .aspectRatio(1.15, contentMode: .fit)
    }
}

// MARK: - Helpers -
private extension PolygonAreaChart {
    // We can shadow ratios for drawing a polygon with all ratios of 1.0
    func points(for rect: CGRect, ratios: [Double]) -> [CGPoint] {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        return (0..<ratios.count).map {
            pointFor(
                center: center,
                radius: radius,
                angle: angle(forIndex: $0),
                scale: CGFloat(ratios[$0])
            )
        }
    }
    
    func angle(forIndex index: Int) -> Angle {
        Angle(radians: 2.0 * .pi / Double(elements.count) * Double(index))
    }
    
    func pointFor(
        center: CGPoint,
        radius: CGFloat,
        angle: Angle,
        scale: CGFloat = 1,
    ) -> CGPoint {
        CGPoint(
            x: center.x + sin(angle.radians) * radius * scale,
            y: center.y - cos(angle.radians) * radius * scale
        )
    }
    
    func anchor(for index: Int) -> UnitPoint {
        switch Double(index) / Double(elements.count) {
        case 0.125...0.375: .leading
        case 0.375...0.625: .top
        case 0.625...0.875: .trailing
        case ...0.125, 0.875...: .bottom
        default: .center
        }
    }
}

#Preview {
    let elements: [PolygonAreaChart.Element] = [
        .init(name: "HP", value: 55, ratioOfMax: 0.2),
        .init(name: "Attack", value: 27, ratioOfMax: 0.2),
        .init(name: "Defense", value: 30, ratioOfMax: 0.22),
        .init(name: "Speed", value: 42, ratioOfMax: 0.6),
        .init(name: "Sp. Atk", value: 200, ratioOfMax: 1),
        .init(name: "Sp. Def", value: 200, ratioOfMax: 0.8),
    ]
    
    PokeDexOverlay {
        PolygonAreaChart(elements: elements)
            .background(Color.yellow.opacity(0.2))
            .frame(maxHeight: 600)
            .padding(20)
    }
}
