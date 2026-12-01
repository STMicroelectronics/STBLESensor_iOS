//
//  NodeDiscoveryConfiguration.swift
//
//  Copyright (c) 2026 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import Foundation

/// Application-specific discovery filters are supplied by composition. Nil uses
/// the SDK's standard advertise parsers; an explicit array is passed unchanged.
public struct NodeDiscoveryConfiguration {
    public var advertiseFilters: [AdvertiseFilter]?
    public var discoveryTimeoutMilliseconds: Int
    public var connectionTimeout: TimeInterval
    public var initialMinRSSI: Int
    public var recoversConnectionFailures: Bool

    public init(advertiseFilters: [AdvertiseFilter]? = nil,
                discoveryTimeoutMilliseconds: Int = 10_000,
                connectionTimeout: TimeInterval = 10,
                initialMinRSSI: Int = -100,
                recoversConnectionFailures: Bool = false) {
        self.advertiseFilters = advertiseFilters
        self.discoveryTimeoutMilliseconds = discoveryTimeoutMilliseconds
        self.connectionTimeout = max(0, connectionTimeout)
        self.initialMinRSSI = initialMinRSSI
        self.recoversConnectionFailures = recoversConnectionFailures
    }
}

public enum NodeDiscoveryConnectionError: Error, LocalizedError, Equatable {
    case timedOut
    case disconnected

    public var errorDescription: String? {
        switch self {
        case .timedOut: return "Couldn't connect to the board. Please refresh and try again."
        case .disconnected: return "The board disconnected. Please refresh and try again."
        }
    }
}
