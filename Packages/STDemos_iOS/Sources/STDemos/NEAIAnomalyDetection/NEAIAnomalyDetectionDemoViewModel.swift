//
//  NEAIAnomalyDetectionDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 17/11/2026.
//

import Foundation
import STBlueSDK

class NEAIAnomalyDetectionDemoViewModel: ObservableObject {
    @Published var phaseData: PhaseType? = nil
    @Published var stateData: StateType? = nil
    @Published var phaseProgressData: UInt8? = nil
    @Published var statusData: StatusType? = nil
    @Published var similarityData: UInt8? = nil
    
    func evaluateSample(_ sample: FeatureSample<NEAIAnomalyDetectionData>) {
        guard let data = sample.data else { return }
        
        let phaseData = data.phase.value
        self.phaseData = phaseData
        
        let stateData = data.state.value
        self.stateData = stateData
        
        let phaseProgressData = data.phaseProgress.value
        self.phaseProgressData = phaseProgressData
        
        let statusData = data.status.value
        self.statusData = statusData
        
        let similarityData = data.similarity.value
        self.similarityData = similarityData
    }
}
