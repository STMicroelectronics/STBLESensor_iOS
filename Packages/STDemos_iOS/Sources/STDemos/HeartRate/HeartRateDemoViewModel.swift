//
//  HeartRateDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 09/11/2026.
//

import Foundation
import STBlueSDK

class HeartRateDemoViewModel: ObservableObject {
    @Published var rate: Int32 = 0
    @Published var energy: Int32 = 0
    @Published var rrInterval: Float = 0
    
    @Published var chartPointsHeartRate: [ChartPoint] = []
    private var NumEntriesHeartRate = 0;
    @Published var chartPointsEnergy: [ChartPoint] = []
    private var NumEntriesEnergy = 0;
    
    @Published var bodySensorLocation: BodySensorLocation = .unknown
    
    @Published var skinContactDetected: Bool = false
    @Published var skinContactSupported: Bool = false
    
    private let maxSize: Int = 30
    
    func evaluateSample(_ sample: FeatureSample<HeartRateData>) {
        if let rate = sample.data?.heartRate.value {
            self.rate = rate
            chartPointsHeartRate.append(ChartPoint(x: Double(NumEntriesHeartRate), y: Double(rate)))
            NumEntriesHeartRate += 1
            
            if chartPointsHeartRate.count > maxSize {
                chartPointsHeartRate.removeFirst()
            }
        }
        if let energy = sample.data?.energyExpended.value {
            self.energy = energy
            
            chartPointsEnergy.append(ChartPoint(x: Double(NumEntriesEnergy), y: Double(energy)))
            NumEntriesEnergy += 1
            
            if chartPointsEnergy.count > maxSize {
                chartPointsEnergy.removeFirst()
            }
            
        }
        if let rrInterval = sample.data?.rrInterval.value {
            self.rrInterval = rrInterval
        }
        
        if let skinContactDetected = sample.data?.skinContactDetected.value {
            self.skinContactDetected = skinContactDetected
        }
        
        if let skinContactSupported = sample.data?.skinContactSupported.value {
            self.skinContactSupported = skinContactSupported
        }
    }
    
    func evaluateSample(_ sample: FeatureSample<BodySensorLocationData>) {
        if let locationCode = sample.data?.locationCode.value {
            self.bodySensorLocation = BodySensorLocation(locationCode)
        }
    }
}
