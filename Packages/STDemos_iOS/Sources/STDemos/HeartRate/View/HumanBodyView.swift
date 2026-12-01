//
//  HumanBodyView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 09/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI

struct HumanBodyView: View {
    
    static let SIZE_RATIO: CGFloat = 2.12
    
    private static let BADGE_RATIO: CGFloat   = 0.07
    
    private static let circleLocationsMap: [BodySensorLocation: (dx: CGFloat, dy: CGFloat)] = [
        .chest: (dx: 0.58, dy: 0.30),
        .earLobe: (dx: 0.40, dy: 0.08),
        .foot: (dx: 0.28, dy: 0.94),
        .wrist:(dx: 0.89, dy: 0.43),
        .hand: (dx: 0.96, dy: 0.52),
        .finger: (dx: 0.96, dy: 0.52),
        .hip: (dx: 0.40, dy: 0.45),
        .topOfShoe: (dx: 0.31, dy: 0.87)
    ]
    
    
    let location: BodySensorLocation
    
    var body: some View {
        
        ZStack {
            GeometryReader { g in
                Image("man-white-cropped", bundle: STDemos.bundle)
                    .renderingMode(.template)
                    .resizable()
                    .foregroundColor(SUIColorLayout.stGray5.color)
                if Self.circleLocationsMap[self.location] != nil {
                    self.getCircle(g)
                }
            }
        }
        
    }
    
    private func getCircle(_ g: GeometryProxy) -> some View {
        let frame = g.frame(in: .local)
        let origin = frame.origin
        let (dx, dy) = Self.circleLocationsMap[location]!
        let size = max(frame.size.width, frame.size.height) * Self.BADGE_RATIO
        return SUIColorLayout.accent.color
        
            .frame(width: size, height: size)
        
            .cornerRadius(30)
            .position(x: origin.x + (frame.size.width * dx), y: origin.y + (frame.size.height * dy))
        
    }
}
