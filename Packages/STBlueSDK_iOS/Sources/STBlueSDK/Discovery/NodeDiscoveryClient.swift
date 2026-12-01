//
//  NodeDiscoveryClient.swift
//
//  Copyright (c) 2026 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import Foundation

/// Transport boundary shared by discovery screens and their test clients.
public protocol NodeDiscoveryClient: AnyObject {
    var discoveredNodes: [Node] { get }
    func addDelegate(_ delegate: BlueDelegate)
    func removeDelegate(_ delegate: BlueDelegate)
    func prepare()
    func start(configuration: NodeDiscoveryConfiguration)
    func stop()
    func reset()
    func connect(_ node: Node)
    func disconnect(_ node: Node)
}

public final class BlueManagerDiscoveryClient: NodeDiscoveryClient {
    private let manager: BlueManager

    public init(manager: BlueManager = .shared) { self.manager = manager }
    public var discoveredNodes: [Node] { manager.discoveredNodes }
    public func addDelegate(_ delegate: BlueDelegate) { manager.addDelegate(delegate) }
    public func removeDelegate(_ delegate: BlueDelegate) { manager.removeDelegate(delegate) }

    public func prepare() {
        // switchToClassicDiscovery() also starts an unfiltered scan. Set the
        // mode without starting that scan, then use the consumer's filters.
        manager.discoveryLeStop()
        manager.scanMode = .classic
    }

    public func start(configuration: NodeDiscoveryConfiguration) {
        if let filters = configuration.advertiseFilters {
            manager.discoveryStart(configuration.discoveryTimeoutMilliseconds, advertiseFilters: filters)
        } else {
            manager.discoveryStart(configuration.discoveryTimeoutMilliseconds)
        }
    }
    public func stop() { manager.discoveryStop() }
    public func reset() { manager.resetDiscovery() }
    public func connect(_ node: Node) { manager.connect(node) }
    public func disconnect(_ node: Node) { manager.disconnect(node) }
}
