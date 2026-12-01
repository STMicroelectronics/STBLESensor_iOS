//
//  NodeDiscoveryRow.swift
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
public struct NodeDiscoveryTheme {
    public var accent: Color
    public var text: Color
    public var muted: Color
    public var cardBackground: Color
    public var favorite: Color

    public init(accent: Color = .accentColor, text: Color = .primary,
                muted: Color = .gray, cardBackground: Color = .white,
                favorite: Color = .yellow) {
        self.accent = accent
        self.text = text
        self.muted = muted
        self.cardBackground = cardBackground
        self.favorite = favorite
    }
}

/// Default SDK firmware presentation. Apps may use it in the row's details slot
/// or replace that slot while keeping the common card and interaction layout.
@available(iOS 15.0, macOS 12.0, *)
public struct NodeDiscoveryFirmwareView: View {
    private let firmware: Firmware?
    private let customFirmwareLabel: String

    public init(firmware: Firmware?, customFirmwareLabel: String = "CUSTOM FIRMWARE") {
        self.firmware = firmware
        self.customFirmwareLabel = customFirmwareLabel
    }

    @ViewBuilder
    public var body: some View {
        if let firmware {
            VStack(alignment: .leading, spacing: 8) {
                if firmware.bleVersionId == 255 {
                    Text(customFirmwareLabel).font(.caption.bold()).foregroundStyle(.red)
                }
                if let maturity = firmware.maturity, maturity != .release {
                    Text(maturity.description).font(.caption.bold()).foregroundStyle(.red)
                }
                Text(firmware.fullName).font(.system(size: 15))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Shared card layout, with consumer-provided name actions, firmware details and
/// metadata icons. Images and theme are injected, so STUI is not a dependency.
@available(iOS 15.0, macOS 12.0, *)
public struct NodeDiscoveryRow<NameAccessory: View, Details: View, StatusIcons: View>: View {
    private let name: String
    private let rssi: Int?
    private let address: String
    private let isSleeping: Bool
    private let hasExtension: Bool
    private let image: Image?
    private let messages: [String]
    private let isFavorite: Bool
    private let theme: NodeDiscoveryTheme
    private let onSelect: () -> Void
    private let onToggleFavorite: () -> Void
    private let nameAccessory: NameAccessory
    private let details: Details
    private let statusIcons: StatusIcons

    public init(node: Node, name: String? = nil, image: Image? = nil,
                messages: [String] = [], isFavorite: Bool,
                theme: NodeDiscoveryTheme = .init(),
                onSelect: @escaping () -> Void, onToggleFavorite: @escaping () -> Void,
                @ViewBuilder nameAccessory: () -> NameAccessory,
                @ViewBuilder details: () -> Details,
                @ViewBuilder statusIcons: () -> StatusIcons) {
        // Snapshot mutable advertised values: a Node reference can stay the same
        // while its RSSI changes, and SwiftUI still needs to redraw the row.
        self.name = name ?? node.name ?? "Unknown"
        self.rssi = node.rssi
        self.address = node.compoundAddress ?? node.id.uuidString
        self.isSleeping = node.isSleeping
        self.hasExtension = node.hasExtension
        self.image = image
        self.messages = messages
        self.isFavorite = isFavorite
        self.theme = theme
        self.onSelect = onSelect
        self.onToggleFavorite = onToggleFavorite
        self.nameAccessory = nameAccessory()
        self.details = details()
        self.statusIcons = statusIcons()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                if let image {
                    Button(action: onSelect) {
                        image.resizable().scaledToFit().frame(width: 64, height: 64)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Connect to \(name)")
                }
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Button(action: onSelect) {
                            Text(name).font(.system(size: 20, weight: .bold))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .layoutPriority(1)
                        nameAccessory
                        Spacer(minLength: 0)
                        Button(action: onToggleFavorite) {
                            Image(systemName: isFavorite ? "pin.fill" : "pin")
                                .foregroundStyle(isFavorite ? theme.favorite : theme.muted)
                                .frame(minWidth: 32, minHeight: 32)
                        }
                        .accessibilityLabel(isFavorite ? "Unpin board" : "Pin board")
                    }
                    .buttonStyle(.plain)
                    Button(action: onSelect) {
                        details.frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .foregroundStyle(theme.accent)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            ForEach(Array(messages.enumerated()), id: \.offset) { _, message in
                Text(message).font(.system(size: 13, weight: .light))
            }
            Divider()
            HStack(spacing: 8) {
                Label("\(rssi ?? 0)dBm", systemImage: "cellularbars").font(.system(size: 14))
                Spacer(minLength: 0)
                if isSleeping { Image(systemName: "moon.zzz.fill").accessibilityLabel("Sleeping") }
                if hasExtension { Image(systemName: "puzzlepiece.extension").accessibilityLabel("Extension connected") }
                statusIcons
                Spacer(minLength: 0)
                Text(address).font(.caption2)
            }
            .foregroundStyle(theme.muted)
        }
        .foregroundStyle(theme.text)
        .padding(16)
        .background(theme.cardBackground, in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
        .accessibilityElement(children: .contain)
    }
}
