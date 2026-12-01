//
//  MEMSSensorFusionDemoViewModel.swift
//
//  Copyright (c) 2026 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import Foundation
import GLKit
import STUI
import STBlueSDK
import STCore

let cubeDefaultScale = Float(1.0)
let maxProximityValue = Float(255)

final class MEMSSensorFusionDemoViewModel: ObservableObject {
    
    @Published var calibrationStatus: AutoConfigurationStatus = .notConfigured
    @Published var proximityEnabled = false
    @Published var hasProximityFeature = false
    @Published var proximityText = ""
    @Published var isShowingCalibrationHint = false
    @Published var isShowingResetSheet = false
    @Published var freeFallMessage: String?
    
    let node: Node
    
    var cubeController: CubeController = CubeController()
    private var resetQuaternion = GLKQuaternionIdentity
    private var needsReset = false
    
    init(node: Node) {
        self.node = node
        
        hasProximityFeature = node.characteristics.features(with: Demo.memsSensorFusion.features)
            .contains { $0 is ProximityFeature }
        
        if hasProximityFeature {
            proximityText = "Distance: Out of range"
        }
    }
    
    func sendCommandOnDebugConsole(_ commandText: String) {
        BlueManager.shared.sendMessageWithoutQueueNoCallBack(
            commandText,
            to: node
        )
    }
    
    func requestReset() {
        isShowingResetSheet = true
    }
    
    func confirmReset() {
        needsReset = true
        isShowingResetSheet = false
    }
    
    func toggleProximity() {
        proximityEnabled.toggle()
        if !proximityEnabled {
            cubeController.setScaleCube(scale: 1.0)
            proximityText = "Distance: Out of range"
        }
    }
    
    func updateCalibration(with status: AutoConfigurationStatus) {
        calibrationStatus = status
        isShowingCalibrationHint = status != .configured
    }
    
    func update(with sample: AnyFeatureSample?) {
        if let sample = sample as? FeatureSample<SensorFusionData>,
           let data = sample.data {
            updateCubeRotation(with: data)
            return
        }
        
        if let sample = sample as? FeatureSample<SensorFusionCompactData>,
           let data = sample.data {
            guard !data.samples.isEmpty else { return }
            
            for index in 0..<data.samples.count {
                let update = { [weak self] in
                    self?.updateCubeRotation(with: data.samples[index])
                }
                
                if index == 0 {
                    update()
                } else {
                    let delta = 0.03 / Double(data.samples.count)
                    DispatchQueue.main.asyncAfter(deadline: .now() + delta) {
                        update()
                    }
                }
            }
            return
        }
        
        if let sample = sample as? FeatureSample<AccelerationEventData>,
           let event = sample.data?.event.value,
           event == .freeFall {
            showFreeFallMessage()
            return
        }
        
        if let sample = sample as? FeatureSample<ProximityData>,
           let distance = sample.data?.distance.value {
            updateProximity(distance: distance)
        }
    }
    
    var resetMessage: String {
        switch node.type {
        case .nucleo, .blueCoin, .sensorTile, .sensorTileBox, .sensorTileBoxPro, .sensorTileBoxProB, .sensorTileBoxProC:
            return "Keep the board as shown in the image"
        default:
            return "Keep the board horizontaly"
        }
    }
    
    var resetImage: UIImage? {
        let schemaImageName = node.type.schemaImageName
        return UIImage(named: schemaImageName, in: STUI.bundle, compatibleWith: nil)
    }
    
    private func updateCubeRotation(with sample: SensorFusionData) {
        guard
            let quaternionI = sample.quaternionI.value,
            let quaternionJ = sample.quaternionJ.value,
            let quaternionK = sample.quaternionK.value,
            let quaternionS = sample.quaternionS.value
                else {
            return
        }
        
        var quaternion = GLKQuaternionMake(quaternionK, quaternionJ, -quaternionI, quaternionS)
        
        if needsReset {
            needsReset = false
            resetQuaternion = GLKQuaternionInvert(quaternion)
        }
        
        quaternion = GLKQuaternionMultiply(resetQuaternion, quaternion)
        
        DispatchQueue.main.async {
            let quaternion = simd_quatf(ix: -quaternion.z, iy: quaternion.y, iz: quaternion.x, r: quaternion.w)
            self.cubeController.setRotation(quaternion)
        }
    }
    
    private func updateProximity(distance: UInt16) {
        guard proximityEnabled else { return }
        
        if distance != ProximityData.outOfrange {
            let scaleDistance = Float.minimum(Float(distance), maxProximityValue)
            cubeController.setScaleCube(scale: scaleDistance / maxProximityValue)
            proximityText = String(format: "Distance: %.0f mm", Float(distance))
        } else {
            cubeController.setScaleCube(scale: 1.0)
            proximityText = "Distance: Out of range"
        }
    }
    
    private func showFreeFallMessage() {
        freeFallMessage = "Free Fall Detected!"
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            if self?.freeFallMessage == "Free Fall Detected!" {
                self?.freeFallMessage = nil
            }
        }
    }
}
