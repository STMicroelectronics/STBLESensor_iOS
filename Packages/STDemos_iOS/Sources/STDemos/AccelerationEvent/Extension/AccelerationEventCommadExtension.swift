//
//  AccelerationEventCommadExtension.swift
//  STDemos
//
//  Created by Luca Pezzoni on 06/11/2026.
//

import STBlueSDK

extension AccelerationEventCommand {
    func getImage() -> String  {
        switch self {
        case .orientation(_):
            return "acc_event_orientation_up"
        case .tilt(_):
            return "acc_event_tilt"
        case .freeFall(_):
            return "acc_event_free_fall"
        case .singleTap(_):
            return "acc_event_single_tap"
        case .doubleTap(_):
            return "acc_event_double_tap"
        case .wakeUp(_):
            return "acc_event_wake_up"
        case .pedometer(_):
            return "pedometer"
        default:
            return "acc_event_none"
        }
    }
    
    func getDisableCommand() -> AccelerationEventCommand {
        switch self {
        case .orientation(_):
            return AccelerationEventCommand.orientation(enabled: false)
        case .multiple(_):
            return AccelerationEventCommand.multiple(enabled: false)
        case .tilt(_):
            return AccelerationEventCommand.tilt(enabled: false)
        case .freeFall(_):
            return AccelerationEventCommand.freeFall(enabled: false)
        case .singleTap(_):
            return AccelerationEventCommand.singleTap(enabled: false)
        case .doubleTap(_):
            return AccelerationEventCommand.doubleTap(enabled: false)
        case .wakeUp(_):
            return AccelerationEventCommand.wakeUp(enabled: false)
        case .pedometer(_):
            return AccelerationEventCommand.pedometer(enabled: false)
        case .none:
            return AccelerationEventCommand.none
        }
    }
    
    func getEnableCommand() -> AccelerationEventCommand {
        switch self {
        case .orientation(_):
            return AccelerationEventCommand.orientation(enabled: true)
        case .multiple(_):
            return AccelerationEventCommand.multiple(enabled: true)
        case .tilt(_):
            return AccelerationEventCommand.tilt(enabled: true)
        case .freeFall(_):
            return AccelerationEventCommand.freeFall(enabled: true)
        case .singleTap(_):
            return AccelerationEventCommand.singleTap(enabled: true)
        case .doubleTap(_):
            return AccelerationEventCommand.doubleTap(enabled: true)
        case .wakeUp(_):
            return AccelerationEventCommand.wakeUp(enabled: true)
        case .pedometer(_):
            return AccelerationEventCommand.pedometer(enabled: true)
        case .none:
            return AccelerationEventCommand.none
        }
    }
    
    public var isMultiple: Bool {
        switch self {
        case .multiple(_):
            return true
        default:
            return false
        }
    }
    
    public var isOrientation: Bool {
        switch self {
        case .orientation(_):
            return true
        default:
            return false
        }
    }
    
    public var isTilt: Bool {
        switch self {
        case .tilt(_):
            return true
        default:
            return false
        }
    }
    
    public var isFreeFall: Bool {
        switch self {
        case .freeFall(_):
            return true
        default:
            return false
        }
    }
    
    public var isSingleTap: Bool {
        switch self {
        case .singleTap(_):
            return true
        default:
            return false
        }
    }
    
    public var isDoubleTap: Bool {
        switch self {
        case .doubleTap(_):
            return true
        default:
            return false
        }
    }
    
    public var isWakeUp: Bool {
        switch self {
        case .wakeUp(_):
            return true
        default:
            return false
        }
    }
    
    public var isPedometer: Bool {
        switch self {
        case .pedometer(_):
            return true
        default:
            return false
        }
    }
}


extension [AccelerationEventCommand] {
    
    func hasFreeFall() -> Bool{
        self.contains {
            guard case .freeFall = $0 else { return false }
            return true
        }
    }
    
    func hasOrientation() -> Bool{
        self.contains {
            guard case .orientation = $0 else { return false }
            return true
        }
    }
    
    func hasTilt() -> Bool{
        self.contains {
            guard case .tilt = $0 else { return false }
            return true
        }
    }
    
    func hasSingleTap() -> Bool{
        self.contains {
            guard case .singleTap = $0 else { return false }
            return true
        }
    }
    
    func hasDoubleTap() -> Bool{
        self.contains {
            guard case .doubleTap = $0 else { return false }
            return true
        }
    }
    
    func hasWakeUp() -> Bool{
        self.contains {
            guard case .wakeUp = $0 else { return false }
            return true
        }
    }
    
    func hasPedometer() -> Bool{
        self.contains {
            guard case .pedometer = $0 else { return false }
            return true
        }
    }
}
