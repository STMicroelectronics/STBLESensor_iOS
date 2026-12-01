//
//  MotionAlgorithmDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 06/11/2026.
//

import Foundation
import STBlueSDK

class MotionAlgorithmDemoViewModel: ObservableObject {
    @Published var algorithm: Algorithm = .none
    @Published var verticalContext: VerticalContext = .unknown
    @Published var poseEstimation: PoseEstimation = .unknown
    @Published var deskTypeDetection: DeskTypeDetection = .unknown
    
    func resetResults() {
        self.verticalContext = .unknown
        self.poseEstimation = .unknown
        self.deskTypeDetection = .unknown
    }
        
    func evaluateSample(_ sample: FeatureSample<MotionAlgorithmData>) {
        if let data = sample.data {
            if let algorithm = data.algorithm.value {
                self.algorithm = algorithm
            }
            self.verticalContext = data.getVerticalContext() ?? .unknown
            self.poseEstimation = data.getPoseEstimation() ?? .unknown
            self.deskTypeDetection = data.getDetectedDeskType() ?? .unknown
        }
    }
}
