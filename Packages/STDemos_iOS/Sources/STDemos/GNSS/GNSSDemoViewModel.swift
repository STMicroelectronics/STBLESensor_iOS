//
//  GNSSDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 12/11/2026.
//

import Foundation
import STBlueSDK

class GNSSDemoViewModel: ObservableObject {
    @Published var latitude: Float = 0.0
    @Published var longitude: Float = 0.0
    @Published var altitude: Float = 0.0
    @Published var validGNSSData: Bool = false
    
    @Published var numberOfSatellites: UInt8 = 0
    @Published var qualityOfSignal: UInt8 = 0
    
    
    func evaluateSample(_ sample: FeatureSample<GNSSData>) {
        
        guard let data = sample.data else { return}
        
        if let latitude = data.latitude.value {
            self.latitude = latitude
            self.validGNSSData = true
        }
        
        if let longitude = data.longitude.value {
            self.longitude = longitude
            //self.validGNSSData = true
        }
        
        if let altitude = data.altitude.value {
            self.altitude = altitude
            //self.validGNSSData = true
        }
        
        if let numberOfSatellites = data.numberOfSatellites.value {
            self.numberOfSatellites = numberOfSatellites
        }
        
        if let qualityOfSignal = data.qualityOfSignal.value {
            self.qualityOfSignal = qualityOfSignal
        }
    }
}
