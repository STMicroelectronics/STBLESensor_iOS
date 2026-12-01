//
//  NodeDiscoveryViewModel.swift
//
//  Copyright (c) 2026 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import Combine
import STBlueSDK
import STCore

/// ST BLE Sensor navigation state composed with the SDK's shared discovery model.
final class NodeDiscoveryViewModel: ObservableObject {
    let discovery: STBlueSDK.NodeDiscoveryViewModel
    @Published var selectedNode: Node?

    private var subscriptions = Set<AnyCancellable>()

    init(configuration: NodeDiscoveryConfiguration = .init(),
         client: NodeDiscoveryClient = BlueManagerDiscoveryClient(),
         favorites: FavoritesService? = Resolver.shared.resolve()) {
        discovery = STBlueSDK.NodeDiscoveryViewModel(
            configuration: configuration, client: client, favorites: favorites
        )
        discovery.objectWillChange
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &subscriptions)
        discovery.onConnected = { [weak self] node in
            self?.selectedNode = node
        }
    }

    var isDiscovering: Bool { discovery.isDiscovering }
    var isConnecting: Bool { discovery.isConnecting }
    var minRSSI: Int {
        get { discovery.minRSSI }
        set { discovery.minRSSI = newValue }
    }
    var connectionErrorMessage: String? { discovery.connectionError?.localizedDescription }

    func start() { discovery.start() }
    func stop() { discovery.stop() }
    func enterBackground() { discovery.enterBackground() }
    func enterForeground() { discovery.enterForeground() }
    func toggleDiscovery() { discovery.toggleDiscovery() }
    func connect(to node: Node) { discovery.connect(to: node) }
    func dismissConnectionError() { discovery.clearConnectionError() }
    func isFavorite(_ node: Node) -> Bool { discovery.isFavorite(node) }
    func toggleFavorite(_ node: Node) { discovery.toggleFavorite(node) }
}
