//
//  LedControlDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 27/10/2026.
//

import Foundation
import STBlueSDK

class LedControlDemoViewModel: ObservableObject {

    let node: Node
    
    public init(node: Node) {
        self.node = node
    }
    
    @Published var status: UInt8 = 0
    @Published var deviceId: UInt8 = 0
    @Published var rssi: Int = 0
    @Published var eventString: String? = nil
    
    func evaluateSample(_ sample: FeatureSample<STM32SwitchStatusData>) {
        guard let status = sample.data?.status.value else {return}
        
        guard let deviceId = sample.data?.deviceId.value else { return}
        
        let eventTime = DateFormatter.localizedString(from: sample.notificationTime, dateStyle: .none, timeStyle: .medium)
        let eventString = "Button pressed: \(eventTime) { \(status) }"
       
        self.status = status
        self.deviceId = deviceId
        self.eventString = eventString
    }
    
    func sendSwitchTypeCommand(_ command: ControlLedCommand) {
        if let switchFeature = node.characteristics.first(with: ControlLedFeature.self) {
            
            BlueManager.shared.sendCommand(
                FeatureCommand(
                    type: command,
                    data: command.payload
                ),
                to: node,
                feature: switchFeature
            )
        }
    }
    
    func updateRSSI(with rssi: Int) {
        DispatchQueue.main.async {
            self.rssi = rssi
        }
    }
}
