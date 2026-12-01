//
//  AccelerationEventDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 06/11/2026.
//

import Foundation
import STBlueSDK

class AccelerationEventDemoViewModel: ObservableObject {
    @Published var accEventWithTimeStamp = AccelerationEventWithTimestampType(event: .none, timestamp: 0)
    @Published var steps: UInt16 = 0
    
    func resetRecognizedEvent() {
        accEventWithTimeStamp = AccelerationEventWithTimestampType(event: .none, timestamp: 0)
    }
    
    func evaluateSample(_ sample: FeatureSample<AccelerationEventData>) {
        if let data = sample.data {
            self.steps = data.steps.value ?? 0
            if let event = data.event.value  {
                self.accEventWithTimeStamp = AccelerationEventWithTimestampType(event: event , timestamp: sample.timestamp)
            }
        }
    }
}

