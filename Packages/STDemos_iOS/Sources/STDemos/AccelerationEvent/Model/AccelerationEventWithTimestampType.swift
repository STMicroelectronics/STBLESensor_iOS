//
//  AccelerationEventWithTimestampType.swift
//  STDemos
//
//  Created by Luca Pezzoni on 06/11/2026.
//

import Foundation
import STBlueSDK


struct AccelerationEventWithTimestampType: Equatable {
    public let event: AccelerationEventType
    public let timestamp: UInt64
}
