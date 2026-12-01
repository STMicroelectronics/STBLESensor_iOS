//
//  ExtendedConfigurationCard.swift
//  STDemos
//
//  Created by Luca Pezzoni on 19/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI

public struct ExtendedConfigurationCard<Content: View>: View {
    
    let title: String
    let iconName: String
    let content: Content
    @State private var isExpanded: Bool
    
    init(
        title: String,
        iconName: String,
        expanded: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.iconName = iconName
        self.content = content()
        _isExpanded = State(initialValue: expanded)
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(iconName, bundle: .module)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .foregroundColor(SUIColorLayout.primary.color)
                
                Text(title)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
                
                Spacer()
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(SUIColorLayout.primary.color)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            isExpanded.toggle()
                        }
                    }
            }
            .padding(.top, 8)
            .frame(maxWidth: .infinity)
            
            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    Divider()
                    
                    content
                }
                .padding(8)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(8)
        .background(Color.white)
        .cornerRadius(8)
        .padding(8)
        .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
    }
}
