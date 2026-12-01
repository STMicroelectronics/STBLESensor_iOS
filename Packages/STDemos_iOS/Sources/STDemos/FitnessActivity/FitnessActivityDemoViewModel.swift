//
//  FitnessActivityDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 05/11/2026.
//

import Foundation
import STBlueSDK

class FitnessActivityDemoViewModel: ObservableObject {
    @Published var activityType: FitnessActivityType = .noActivity
    @Published var activityCounter: UInt16 = 0
    
    func evaluateSample(_ sample: FeatureSample<FitnessActivityData>) {
        if let data = sample.data {
            if let activityType = data.type.value {
                self.activityType = activityType
            }
            if let activityCounter = data.counter.value {
                self.activityCounter = activityCounter
            }
        }
    }
}
