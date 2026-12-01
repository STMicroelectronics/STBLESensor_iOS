//
//  STMeasureSliderView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 12/11/2026.
//

import SwiftUI
import STUI

struct STMeasureSliderView: View {
    let distance: Double
    let title: String
    let minValue: Int
    let maxValue: Int
    let measureTitle: String
    let unit: String?
        
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title3)
                .fontWeight(.medium)
                .foregroundColor(SUIColorLayout.primary.color)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("\(measureTitle): \(Int(distance))\(unit != nil ? " [\(unit!)]" : "")")
                    .font(.subheadline)
                    .foregroundColor(SUIColorLayout.primary.color)
                
                CustomSlider(
                    value: distance,
                    range: Double(minValue)...Double(maxValue),
                    trackColor: SUIColorLayout.notActive.color,
                    fillColor: SUIColorLayout.primary.color,
                    thumbColor: SUIColorLayout.primary.color
                )
                .frame(height: 16)
                
                // Min & Max Labels
                HStack {
                    Text("\(minValue)")
                    Spacer()
                    Text("\(maxValue)")
                }
                .font(.subheadline)
                .foregroundColor(SUIColorLayout.primary.color)
            }
            .padding(.leading, 8)
        }
        .padding(8)
        .background(Color.white)
        .cornerRadius(8)
        .padding(8)
        .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
    }
}

// Custom Slider Component for exact visual styling
struct CustomSlider: View {
    let value: Double
    let range: ClosedRange<Double>
    let trackColor: Color
    let fillColor: Color
    let thumbColor: Color
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let thumbSize: CGFloat = 12
            let trackHeight: CGFloat = 10
            let availableWidth = width - thumbSize
            
            // Calculate progress (0.0 to 1.0)
            let progress = CGFloat((value - range.lowerBound) / (range.upperBound - range.lowerBound))
            let offsetX = progress * availableWidth
            
            ZStack(alignment: .leading) {
                // Background Track
                Capsule()
                    .fill(trackColor)
                    .frame(height: trackHeight)
                
                // Active Progress Track
                Capsule()
                    .fill(fillColor)
                    .frame(width: offsetX + (thumbSize / 2), height: trackHeight)
                
//                // Thumb Circle
//                Circle()
//                    .fill(thumbColor)
//                    .frame(width: thumbSize, height: thumbSize)
//                    .offset(x: offsetX)
            }
            .frame(height: geometry.size.height)
        }
    }
}
