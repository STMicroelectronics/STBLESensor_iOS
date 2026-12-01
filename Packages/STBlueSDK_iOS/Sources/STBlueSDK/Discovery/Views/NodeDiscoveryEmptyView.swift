//
//  NodeDiscoveryEmptyView.swift
//
//  Copyright (c) 2026 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import SwiftUI

@available(iOS 15.0, macOS 12.0, *)
public struct NodeDiscoveryEmptyView<Action: View>: View {
    private let image: Image?
    private let title: String
    private let message: String
    private let theme: NodeDiscoveryTheme
    private let action: Action

    public init(image: Image? = nil, title: String, message: String,
                theme: NodeDiscoveryTheme = .init(),
                @ViewBuilder action: () -> Action) {
        self.image = image
        self.title = title
        self.message = message
        self.theme = theme
        self.action = action()
    }

    public var body: some View {
        VStack(spacing: 10) {
            if let image {
                image.resizable().scaledToFit().frame(maxWidth: 220).accessibilityHidden(true)
            }
            Text(title).font(.system(size: 30)).multilineTextAlignment(.center)
            Text(message).font(.system(size: 13, weight: .light))
                .foregroundStyle(theme.text).multilineTextAlignment(.center)
                .padding(.bottom, 10)
            action
        }
        .padding(20)
        .frame(maxWidth: .infinity)
    }
}
