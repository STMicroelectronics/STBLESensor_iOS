//
//  NodeDiscoveryList.swift
//
//  Copyright (c) 2026 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import SwiftUI

/// Shared scroll/empty/refresh behavior. Consumers supply their row, empty state,
/// footer, navigation and lifecycle calls; no application routes are embedded.
@available(iOS 15.0, macOS 12.0, *)
public struct NodeDiscoveryList<Row: View, EmptyContent: View, Footer: View>: View {
    @ObservedObject private var discovery: NodeDiscoveryViewModel
    private let row: (Node) -> Row
    private let emptyContent: () -> EmptyContent
    private let footer: () -> Footer

    public init(discovery: NodeDiscoveryViewModel,
                @ViewBuilder row: @escaping (Node) -> Row,
                @ViewBuilder emptyContent: @escaping () -> EmptyContent,
                @ViewBuilder footer: @escaping () -> Footer) {
        self.discovery = discovery
        self.row = row
        self.emptyContent = emptyContent
        self.footer = footer
    }

    public var body: some View {
        GeometryReader { geometry in
            ScrollView {
                if discovery.filteredNodes.isEmpty {
                    emptyContent()
                        .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(discovery.filteredNodes, id: \.id) { row($0) }
                        footer()
                    }
                    .padding(16)
                }
            }
            .refreshable { discovery.restartDiscovery() }
            .disabled(discovery.isConnecting)
        }
    }
}
