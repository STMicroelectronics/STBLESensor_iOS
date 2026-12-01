//
//  ColorAmbientLightDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 13/11/2026.
//

import Foundation
import STBlueSDK

class ColorAmbientLightDemoViewModel: ObservableObject {
    @Published var lux: UInt32? = nil
    @Published var cct: UInt16? = nil
    @Published var uvIndex: UInt16? = nil
    
    func evaluateSample(_ sample: FeatureSample<ColorAmbientLightData>) {
        guard let data = sample.data else {return }
        
        if let lux = data.lux.value {
            self.lux = lux
        }
        
        if let cct = data.cct.value {
            self.cct = cct
        }
        
        if let uvIndex = data.uvIndex.value {
            self.uvIndex = uvIndex
        }
    }
}
