//
//  CubeContainerView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 03/11/2026.
//

import RealityKit

final class CubeController {
    var cubeEntity: ModelEntity?
    
    private let scaleMin: Float = 0.2
    private let scaleMax: Float = 1.0
    
    func setRotation(_ quaternion: simd_quatf) {
        cubeEntity?.transform.rotation = quaternion
    }
    
    func setScaleCube(scale: Float) {
        let clampedScale = self.scaleMin + ((self.scaleMax - self.scaleMin) * scale)
        cubeEntity?.scale = SIMD3<Float>(repeating: clampedScale)
    }
}
