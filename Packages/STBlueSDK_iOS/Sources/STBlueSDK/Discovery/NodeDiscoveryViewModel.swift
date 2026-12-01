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

import Foundation
import Combine
import CoreBluetooth
import STCore

/// Shared discovery state.
/// A connected board stays connected while the consumer opens its detail flow.
/// Returning with start() disconnects that board and resumes discovery.
public final class NodeDiscoveryViewModel: NSObject, ObservableObject {
    @Published public private(set) var discoveredNodes: [Node] = []
    @Published public private(set) var isDiscovering = false
    @Published public private(set) var isConnecting = false
    @Published public private(set) var connectingNode: Node?
    @Published public private(set) var connectionError: NodeDiscoveryConnectionError?
    @Published public var minRSSI: Int

    public let configuration: NodeDiscoveryConfiguration
    public private(set) var isActive = false
    public private(set) var isSuspended = false
    public var onConnected: ((Node) -> Void)?

    private let client: NodeDiscoveryClient
    private let favorites: FavoritesService?
    private var timeoutWork: DispatchWorkItem?
    private var handedOffNode: Node?
    private var hasRetriedConnection = false

    public init(configuration: NodeDiscoveryConfiguration = .init(),
                client: NodeDiscoveryClient = BlueManagerDiscoveryClient(),
                favorites: FavoritesService? = Resolver.shared.resolve()) {
        self.configuration = configuration
        self.client = client
        self.favorites = favorites
        self.minRSSI = configuration.initialMinRSSI
        super.init()
    }

    deinit {
        timeoutWork?.cancel()
        client.removeDelegate(self)
        if isActive { client.stop() }
        if let node = connectingNode { client.disconnect(node) }
        if let node = handedOffNode { client.disconnect(node) }
    }

    public var filteredNodes: [Node] {
        let nodes = discoveredNodes.filter { ($0.rssi ?? 0) >= minRSSI }
        return nodes.filter { isFavorite($0) } + nodes.filter { !isFavorite($0) }
    }

    public func clearConnectionError() { connectionError = nil }

    /// Re-enable scanning after a consumer-owned prompt without leaving the view.
    public func resumeDiscovery() {
        restartDiscovery()
    }

    public func start() {
        guard !isActive else { return }
        isActive = true
        isSuspended = false
        client.addDelegate(self)
        client.prepare()
        if let node = handedOffNode { client.disconnect(node); handedOffNode = nil }
        restartDiscovery()
    }

    public func stop() {
        guard isActive else { return }
        isActive = false
        timeoutWork?.cancel()
        client.removeDelegate(self)
        client.stop()
        cancelConnection()
        isDiscovering = false
    }

    public func enterBackground() {
        guard isActive else { return }
        client.stop()
        if !isSuspended {
            client.reset()
            cancelConnection()
            discoveredNodes = []
        }
        isDiscovering = false
    }

    public func enterForeground() {
        if isActive, !isConnecting, !isSuspended { restartDiscovery() }
    }

    public func restartDiscovery() {
        guard isActive, !isConnecting else { return }
        isSuspended = false
        if let node = handedOffNode { client.disconnect(node); handedOffNode = nil }
        client.stop()
        client.reset()
        discoveredNodes = []
        isDiscovering = true
        client.start(configuration: configuration)
    }

    public func toggleDiscovery() {
        guard !isConnecting else { return }
        if isDiscovering { client.stop(); isDiscovering = false }
        else { restartDiscovery() }
    }

    public func connect(to node: Node) {
        guard isActive, !isConnecting else { return }
        isSuspended = false
        if let previous = handedOffNode, previous === node,
           node.isConnected, node.peripheral.state == .connected {
            connectionError = nil
            isSuspended = true
            onConnected?(node)
            return
        }
        if let previous = handedOffNode {
            if previous !== node { client.disconnect(previous) }
            handedOffNode = nil
        }
        connectionError = nil
        hasRetriedConnection = false
        connectingNode = node
        isConnecting = true
        client.stop()
        isDiscovering = false
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.connectingNode === node else { return }
            self.failConnection(.timedOut)
        }
        timeoutWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + configuration.connectionTimeout, execute: work)
        client.connect(node)
    }

    public func cancelConnection() {
        timeoutWork?.cancel()
        timeoutWork = nil
        let node = connectingNode
        connectingNode = nil
        isConnecting = false
        if let node { client.disconnect(node) }
    }

    private func failConnection(_ error: NodeDiscoveryConnectionError) {
        cancelConnection()
        if configuration.recoversConnectionFailures {
            restartDiscovery()
        } else {
            connectionError = error
        }
    }

    public func isFavorite(_ node: Node) -> Bool { favorites?.isFavorite(node: node) ?? false }
    public func toggleFavorite(_ node: Node) {
        if isFavorite(node) { favorites?.removeNodeFromFavorites(node: node) }
        else { favorites?.addNodeToFavorites(node: node) }
        objectWillChange.send()
    }

    private func updateNodes() {
        guard isActive else { return }
        discoveredNodes = client.discoveredNodes
    }
}

extension NodeDiscoveryViewModel: BlueDelegate {
    public func manager(_ manager: BlueManager, didDiscover node: Node) {
        DispatchQueue.main.async { [weak self] in self?.updateNodes() }
    }
    public func manager(_ manager: BlueManager, didRemoveDiscovered nodes: [Node]) {
        DispatchQueue.main.async { [weak self] in self?.updateNodes() }
    }
    public func manager(_ manager: BlueManager, discoveringStatus isDiscovering: Bool) {
        DispatchQueue.main.async { [weak self] in
            guard let self, self.isActive else { return }
            self.isDiscovering = isDiscovering
        }
    }
    public func manager(_ manager: BlueManager, didChangeStateFor node: Node) {
        DispatchQueue.main.async { [weak self] in
            guard let self, self.isActive, self.connectingNode === node else { return }
            if node.isConnected, node.peripheral.state == .connected {
                self.timeoutWork?.cancel()
                self.timeoutWork = nil
                self.connectingNode = nil
                self.isConnecting = false
                self.handedOffNode = node
                self.isSuspended = true
                self.onConnected?(node)
            } else if node.state == .disconnected, node.peripheral.state == .disconnected {
                if self.configuration.recoversConnectionFailures, !self.hasRetriedConnection {
                    self.hasRetriedConnection = true
                    self.client.connect(node)
                } else {
                    self.failConnection(.disconnected)
                }
            }
        }
    }
    public func manager(_ manager: BlueManager, didUpdateValueFor node: Node, feature: Feature, sample: AnyFeatureSample?) {}
    public func manager(_ manager: BlueManager, didReceiveCommandResponseFor node: Node, feature: Feature, response: FeatureCommandResponse) {}
    public func manger(_ service: BlueManager, receivedDebugConsoleDataFor node: Node, data: Data) {}
}
