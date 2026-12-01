//
//  AccEventSupportedTypesForBoardModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 06/11/2026.
//

import STBlueSDK

struct AccEventSupportedTypesForBoardModel{
    
    private let NUCLEO_SUPPORTED_EVENT : [AccelerationEventCommand] = [
        AccelerationEventCommand.none,
        AccelerationEventCommand.multiple(enabled: true),
        AccelerationEventCommand.orientation(enabled: true),
        AccelerationEventCommand.doubleTap(enabled: true),
        AccelerationEventCommand.freeFall(enabled: true),
        AccelerationEventCommand.pedometer(enabled: true),
        AccelerationEventCommand.singleTap(enabled: true),
        AccelerationEventCommand.tilt(enabled: true),
        AccelerationEventCommand.wakeUp(enabled: true)
    ]
    
    
    private let BCNWBCB_SUPPORTED_EVENT : [AccelerationEventCommand] = [
        AccelerationEventCommand.none,
        AccelerationEventCommand.multiple(enabled: true),
        AccelerationEventCommand.orientation(enabled: true),
        AccelerationEventCommand.doubleTap(enabled: true),
        AccelerationEventCommand.freeFall(enabled: true),
        AccelerationEventCommand.pedometer(enabled: true),
        AccelerationEventCommand.singleTap(enabled: true),
        AccelerationEventCommand.tilt(enabled: true),
        AccelerationEventCommand.wakeUp(enabled: true)
    ]
    
    private let SENSORTILEBOX_SUPPORTED_EVENT : [AccelerationEventCommand] = [
        AccelerationEventCommand.none,
        //AccelerationEventCommand.multiple(enabled: true), //Disabled like Android Application
        AccelerationEventCommand.orientation(enabled: true),
        AccelerationEventCommand.doubleTap(enabled: true),
        AccelerationEventCommand.freeFall(enabled: true),
        AccelerationEventCommand.singleTap(enabled: true),
        AccelerationEventCommand.tilt(enabled: true),
        AccelerationEventCommand.wakeUp(enabled: true)
    ]
    
    private let STWIN_SUPPORTED_EVENT : [AccelerationEventCommand] = [
        AccelerationEventCommand.none,
        AccelerationEventCommand.freeFall(enabled: true),
        AccelerationEventCommand.pedometer(enabled: true),
        AccelerationEventCommand.singleTap(enabled: true),
        AccelerationEventCommand.tilt(enabled: true),
        AccelerationEventCommand.wakeUp(enabled: true)
    ]
    
    private let IDB008_SUPPORTED_EVENT : [AccelerationEventCommand] = [
        AccelerationEventCommand.none,
        AccelerationEventCommand.freeFall(enabled: true),
        AccelerationEventCommand.pedometer(enabled: true),
        AccelerationEventCommand.singleTap(enabled: true),
        AccelerationEventCommand.tilt(enabled: true),
        AccelerationEventCommand.wakeUp(enabled: true)
    ]
    
    private let BCN002V1_SUPPORTED_EVENT : [AccelerationEventCommand] = [
        AccelerationEventCommand.none,
        AccelerationEventCommand.freeFall(enabled: true),
        AccelerationEventCommand.pedometer(enabled: true),
        AccelerationEventCommand.singleTap(enabled: true),
        AccelerationEventCommand.tilt(enabled: true),
        AccelerationEventCommand.wakeUp(enabled: true)
    ]
    
    private let PROTEUS_SUPPORTED_EVENT : [AccelerationEventCommand] = [
        AccelerationEventCommand.none,
        AccelerationEventCommand.wakeUp(enabled: true)
    ]
    
    
    func getSupportedEvents(type: NodeType) -> [AccelerationEventCommand]? {
        switch type {
        case .stEvalIDB008VX:
            return IDB008_SUPPORTED_EVENT
        case .stEvalBCN002V1:
            return BCN002V1_SUPPORTED_EVENT
        case .sensorTileBox, .sensorTileBoxPro, .sensorTileBoxProB, .sensorTileBoxProC:
            return SENSORTILEBOX_SUPPORTED_EVENT
        case .bcnwbcb:
            return BCNWBCB_SUPPORTED_EVENT
        case .stEvalSTWINKIT1, .stEvalSTWINKT1B, .stWinBox, .stWinBoxB:
            return STWIN_SUPPORTED_EVENT
        case .proteus:
            return PROTEUS_SUPPORTED_EVENT
        case .sensorTile, .blueCoin, .wb55NucleoBoard, .wba55CGNucleoBoard, .nucleo, .nucleoF401RE, .nucleoL476RG, .nucleoL053R8, .nucleoF446RE:
            return NUCLEO_SUPPORTED_EVENT
        default:
            return nil
        }
    }
    
    func getDefaultEvent(type: NodeType) -> AccelerationEventCommand {
        switch type {
        case .stEvalIDB008VX:
            return AccelerationEventCommand.freeFall(enabled: true)
        case .sensorTile, .blueCoin, .wb55NucleoBoard, .wba55CGNucleoBoard, .nucleo, .nucleoF401RE, .nucleoF446RE, .nucleoL053R8, .nucleoL476RG, .sensorTileBox, .sensorTileBoxPro, .sensorTileBoxProB, .sensorTileBoxProC, .stEvalSTWINKIT1, .stEvalSTWINKT1B, .stWinBox, .stWinBoxB, .bcnwbcb:
            return AccelerationEventCommand.orientation(enabled: true)
        case .stEvalBCN002V1, .proteus:
            return AccelerationEventCommand.wakeUp(enabled: true)
        default:
            return AccelerationEventCommand.none
        }
    }
}
