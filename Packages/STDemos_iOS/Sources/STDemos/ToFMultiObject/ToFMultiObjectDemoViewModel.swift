//
//  ToFMultiObjectDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 12/11/2026.
//

import Foundation
import STBlueSDK

class ToFMultiObjectDemoViewModel: ObservableObject {
    @Published var isPresenceDetectionModeActivated: Bool = false
    
    @Published var objOne: UInt16 = 0
    @Published var objTwo: UInt16 = 0
    @Published var objThree: UInt16 = 0
    @Published var objFour: UInt16 = 0
    
    @Published var numberOfObjectsFound: UInt8 = 0
    @Published var numberOfPresencesFound: UInt8 = 0
    
    func evaluateSample(_ sample: FeatureSample<ToFMultiObjectData>) {
        guard let data = sample.data else {return }
        
        if !isPresenceDetectionModeActivated {
            //print("Evaluate sample with number of objects found: \(data.numberOfObjectsFound.value ?? 0)")
            if let numberOfObject = data.numberOfObjectsFound.value {
                numberOfObjectsFound = numberOfObject
            }
            
            if let obj1Distance = data.objOne.value {
                objOne = obj1Distance
            }
            
            if let obj2Distance = data.objTwo.value {
                objTwo = obj2Distance
            }
            
            if let obj3Distance = data.objThree.value {
                objThree = obj3Distance
            }
            
            if let obj4Distance = data.objFour.value {
                objFour = obj4Distance
            }
        } else {
            //print("Evaluate sample with number of presences found: \(data.numberOfPresencesFound.value ?? 0)")
            if let numberOfPresence = data.numberOfPresencesFound.value {
                numberOfPresencesFound = numberOfPresence
            }
        }
    }
}
