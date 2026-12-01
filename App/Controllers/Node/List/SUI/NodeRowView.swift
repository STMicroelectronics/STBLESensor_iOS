//
//  NodeRowView.swift
//
//  Copyright (c) 2026 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import SwiftUI
import STBlueSDK
import STCore
import STUI

struct NodeRowView: View {
    let node: Node
    @ObservedObject var viewModel: NodeDiscoveryViewModel

    private var firmware: Firmware? {
        guard
            let catalogService: CatalogService = Resolver.shared.resolve(),
            let catalog = catalogService.catalog
        else {
            return nil
        }

        return catalog.v2Firmware(
            with: node.deviceId.longHex,
            firmwareId: UInt32(node.bleFirmwareVersion).longHex
        )
    }

    private var messages: [String] {
        guard let firmware else { return [] }
        return [node.firstExtraMessage(with: firmware), node.secondExtraMessage(with: firmware)]
            .compactMap { $0 }
    }

    var body: some View {
        NodeDiscoveryRow(
            node: node,
            image: node.image.map { Image(uiImage: $0) },
            messages: messages,
            isFavorite: viewModel.isFavorite(node),
            theme: NodeDiscoveryTheme(
                accent: SUIColorLayout.primary.color,
                text: SUIColorLayout.stGray1.color,
                muted: SUIColorLayout.stGray2.color,
                favorite: SUIColorLayout.yellow.color
            ),
            onSelect: { viewModel.connect(to: node) },
            onToggleFavorite: { viewModel.toggleFavorite(node) }
        ) {
            SwiftUI.EmptyView()
        } details: {
            NodeDiscoveryFirmwareView(firmware: firmware)
        } statusIcons: {
            if let firmware {
                ForEach(Array(node.imageIndexes(with: firmware).enumerated()), id: \.offset) { _, index in
                    if index >= 0, index < 255, index < ImageLayout.SDKV2.images.count {
                        Image(ImageLayout.SDKV2.images[index], bundle: STUI.bundle)
                            .resizable()
                            .renderingMode(.template)
                            .scaledToFit()
                            .frame(width: 20, height: 20)
                            .accessibilityHidden(true)
                    }
                }
            }
        }
    }
}
