//
//  AccelerationEventTypeExtension.swift
//  STDemos
//
//  Created by Luca Pezzoni on 06/11/2026.
//

import STBlueSDK

extension AccelerationEventType {
    func getImage() -> String?  {
        switch self {
        case .orientationTopLeft:
            return "acc_event_orientation_top_left"
        case .orientationTopRight:
            return "acc_event_orientation_top_right"
        case .orientationBottomLeft:
            return "acc_event_orientation_bottom_left"
        case .orientationBottomRight:
            return "acc_event_orientation_bottom_right"
        case .orientationUp:
            return "acc_event_orientation_up"
        case .orientationDown:
            return "acc_event_orientation_down"
        default:
            return nil
        }
    }
}
