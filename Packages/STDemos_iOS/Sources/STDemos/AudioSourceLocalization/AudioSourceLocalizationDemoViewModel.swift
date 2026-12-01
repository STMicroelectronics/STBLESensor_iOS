//
//  AudioSourceLocalizationDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 13/11/2026.
//

import Foundation
import STBlueSDK

class AudioSourceLocalizationDemoViewModel: ObservableObject {
    @Published var lowSensitivity: Bool = false
    @Published var angle: Int16? = nil
    
    
    func evaluateSample(_ sample: FeatureSample<DirectionOfArrivalData>) {
        guard let data = sample.data else {return }
        
        if let angle = data.angle.value {
            self.angle = angle
        }
    }
}
