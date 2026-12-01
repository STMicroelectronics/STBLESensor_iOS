//
//  BodySensorLocation.swift
//  STBlueSDK
//
//  Created by Luca Pezzoni on 09/11/2026.
//

public enum BodySensorLocation: CustomStringConvertible {
    case other
    case chest
    case wrist
    case finger
    case hand
    case earLobe
    case foot
    case hip
    case topOfShoe
    case unknown
    
    // Custom initializer taking the location code
    public init(_ locationCode: UInt8) {
        switch locationCode {
        case 0: self = .other
        case 1: self = .chest
        case 2: self = .wrist
        case 3: self = .finger
        case 4: self = .hand
        case 5: self = .earLobe
        case 6: self = .foot
        case 7: self = .hip
        case 8: self = .topOfShoe
        default: self = .unknown
        }
    }
    
    public var description: String {
        return switch self {
        case .other: "Other"
        case .chest: "Chest"
        case .wrist: "Wrist"
        case .finger: "Finger"
        case .hand: "Hand"
        case .earLobe: "Ear Lobe"
        case .foot: "Foot"
        case .hip: "Hip"
        case .topOfShoe: "Top Of Shoe"
        case .unknown: "Unknown"
        }
    }
}

