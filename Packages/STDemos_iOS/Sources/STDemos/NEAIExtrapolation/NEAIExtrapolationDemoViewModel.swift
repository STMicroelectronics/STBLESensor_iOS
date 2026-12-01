//
//  NEAIExtrapolationDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 18/11/2026.
//

import Foundation
import STBlueSDK

class NEAIExtrapolationDemoViewModel: ObservableObject {
    @Published var phaseValue: NEAIExtrapolationPhaseType? = nil
    @Published var stateValue: NEAIExtrapolationStateType? = nil
    @Published var target: Float? = nil
    @Published var unit: String? = nil
    @Published var stub: Bool?
    
    func evaluateSample(_ sample: FeatureSample<NEAIExtrapolationData>) {
        guard let data = sample.data else { return }
        
        let phaseValue = data.neaiExtrapolation.value?.phase
        self.phaseValue = phaseValue
        
        let stateValue = data.neaiExtrapolation.value?.state
        self.stateValue = stateValue
        
        let target = data.neaiExtrapolation.value?.target
        self.target = target
        
        let unit = data.neaiExtrapolation.value?.unit
        self.unit = unit
        
        let stub = data.neaiExtrapolation.value?.stub
        self.stub = stub
    }
}
