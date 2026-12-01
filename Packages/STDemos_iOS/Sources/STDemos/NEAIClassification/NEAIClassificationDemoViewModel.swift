//
//  NEAIClassificationDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 18/11/2026.
//

import Foundation
import STBlueSDK

class NEAIClassificationDemoViewModel: ObservableObject {
    @Published var phaseData: NEAIClassPhaseType? = nil
    @Published var modeValue: NEAIClassModeType? = nil
    @Published var stateValue: NEAIClassStateType? = nil
    @Published var classNumberValue: UInt8? = nil
    @Published var mostProbableClassValue: UInt8? = nil
    @Published var prob1Value: UInt8? = nil
    @Published var prob2Value: UInt8? = nil
    @Published var prob3Value: UInt8? = nil
    @Published var prob4Value: UInt8? = nil
    @Published var prob5Value: UInt8? = nil
    @Published var prob6Value: UInt8? = nil
    @Published var prob7Value: UInt8? = nil
    @Published var prob8Value: UInt8? = nil
    
    func evaluateSample(_ sample: FeatureSample<NEAIClassificationData>) {
        guard let data = sample.data else { return }
        
        let phaseValue = data.phase?.value
        self.phaseData = phaseValue
        
        let modeValue = data.mode.value
        self.modeValue = modeValue
        
        let stateValue = data.state?.value
        self.stateValue = stateValue
        
        let classNumberValue = data.classesNumber?.value
        self.classNumberValue = classNumberValue
        
        let mostProbableClassValue = data.classMajorProbability?.value
        self.mostProbableClassValue = mostProbableClassValue
        
        let prob1Value = data.class1Probability?.value
        self.prob1Value = prob1Value
        
        let prob2Value = data.class2Probability?.value
        self.prob2Value = prob2Value
        
        let prob3Value = data.class3Probability?.value
        self.prob3Value = prob3Value
        
        let prob4Value = data.class4Probability?.value
        self.prob4Value = prob4Value
        
        let prob5Value = data.class5Probability?.value
        self.prob5Value = prob5Value
        
        let prob6Value = data.class6Probability?.value
        self.prob6Value = prob6Value
        
        let prob7Value = data.class7Probability?.value
        self.prob7Value = prob7Value
        
        let prob8Value = data.class8Probability?.value
        self.prob8Value = prob8Value
    }
}
