//
//  NodeDiscoveryRSSIFilter.swift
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
public struct NodeDiscoveryRSSIFilter: View {
    @Binding private var minRSSI: Int
    @Environment(\.dismiss) private var dismiss
    private let title: String
    private let tint: Color

    public init(minRSSI: Binding<Int>, title: String = "Filter boards", tint: Color = .accentColor) {
        _minRSSI = minRSSI
        self.title = title
        self.tint = tint
    }

    public var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text(title).font(.headline)
                Spacer()
                Button { dismiss() } label: { Image(systemName: "chevron.down") }
                    .accessibilityLabel("Close filter")
            }
            Slider(value: Binding(get: { Double(minRSSI) }, set: { minRSSI = Int($0) }), in: -100 ... -4, step: 1)
                .accessibilityLabel("Minimum signal strength")
                .accessibilityValue("\(minRSSI) dBm")
            HStack { Text("-100 dBm"); Spacer(); Text("\(minRSSI) dBm"); Spacer(); Text("-4 dBm") }
                .font(.caption)
        }
        .padding(20)
        .tint(tint)
    }
}
