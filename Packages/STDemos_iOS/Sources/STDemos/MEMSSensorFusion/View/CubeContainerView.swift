//
//  CubeContainerView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 03/11/2026.
//

import SwiftUI
import RealityKit
import CoreMotion
import simd
import STUI

struct CubeContainerView: UIViewRepresentable {
    let controller: CubeController
    
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        // Keep texture colors unmodified by AR post-processing.
        arView.renderOptions.insert(.disableHDR)
        arView.environment.background = .color(.white)
        
        // Create anchor entity at the origin
        let anchorEntity = AnchorEntity(world: [0, 0, -0.5])
        
        // Create cube entity (UVs map one atlas tile per face: 3 columns x 2 rows).
        let cubeSize: Float = cubeDefaultScale
        let mesh = makeAtlasCubeMesh(size: cubeSize)
        
        var material = UnlitMaterial()
        if let uiImage = UIImage(named: "texture_cube_new_alpha", in: STDemos.bundle, compatibleWith: nil),
           let cgImage = uiImage.cgImage,
           let texture = try? TextureResource.generate(from: cgImage, options: .init(semantic: .color)) {
            material.color = .init(tint: .white, texture: .init(texture))
            //material.blending = .transparent(opacity: .init(texture: .init(texture)))
            material.blending = .transparent(opacity: 1.0)
        } else {
            material.color = .init(tint: .gray)
        }
        
        
        let cubeEntity = ModelEntity(mesh: mesh, materials: [material])
        
        cubeEntity.name = "cube"
        
        anchorEntity.addChild(cubeEntity)
        arView.scene.addAnchor(anchorEntity)
        
        controller.cubeEntity = cubeEntity
        
        return arView
    }
    
    private func makeAtlasCubeMesh(size: Float) -> MeshResource {
        let h = size * 0.5
        
        // Tile indices in a 3x2 atlas: top row [0,1,2], bottom row [3,4,5].
        let uvFront = Convert(tile: 0)
        let uvRight = Convert(tile: 1)
        let uvBack = Convert(tile: 2)
        let uvLeft = Convert(tile: 3)
        let uvTop = Convert(tile: 4)
        let uvBottom = Convert(tile: 5)
        
        var positions: [SIMD3<Float>] = []
        var normals: [SIMD3<Float>] = []
        var uvs: [SIMD2<Float>] = []
        var indices: [UInt32] = []
        
        func appendFace(_ p0: SIMD3<Float>, _ p1: SIMD3<Float>, _ p2: SIMD3<Float>, _ p3: SIMD3<Float>, normal: SIMD3<Float>, uv: [SIMD2<Float>]) {
            let start = UInt32(positions.count)
            positions += [p0, p1, p2, p3]
            normals += [normal, normal, normal, normal]
            uvs += uv
            indices += [start, start + 1, start + 2, start, start + 2, start + 3]
        }
        
        // Front (+Z)
        appendFace(
            SIMD3(-h, -h,  h), SIMD3( h, -h,  h), SIMD3( h,  h,  h), SIMD3(-h,  h,  h),
            normal: SIMD3(0, 0, 1), uv: uvFront
        )
        // Right (+X)
        appendFace(
            SIMD3( h, -h,  h), SIMD3( h, -h, -h), SIMD3( h,  h, -h), SIMD3( h,  h,  h),
            normal: SIMD3(1, 0, 0), uv: uvRight
        )
        // Back (-Z)
        appendFace(
            SIMD3( h, -h, -h), SIMD3(-h, -h, -h), SIMD3(-h,  h, -h), SIMD3( h,  h, -h),
            normal: SIMD3(0, 0, -1), uv: uvBack
        )
        // Left (-X)
        appendFace(
            SIMD3(-h, -h, -h), SIMD3(-h, -h,  h), SIMD3(-h,  h,  h), SIMD3(-h,  h, -h),
            normal: SIMD3(-1, 0, 0), uv: uvLeft
        )
        // Top (+Y)
        appendFace(
            SIMD3(-h,  h,  h), SIMD3( h,  h,  h), SIMD3( h,  h, -h), SIMD3(-h,  h, -h),
            normal: SIMD3(0, 1, 0), uv: uvTop
        )
        // Bottom (-Y)
        appendFace(
            SIMD3(-h, -h, -h), SIMD3( h, -h, -h), SIMD3( h, -h,  h), SIMD3(-h, -h,  h),
            normal: SIMD3(0, -1, 0), uv: uvBottom
        )
        
        var descriptor = MeshDescriptor(name: "atlasCube")
        descriptor.positions = MeshBuffers.Positions(positions)
        descriptor.normals = MeshBuffers.Normals(normals)
        descriptor.textureCoordinates = MeshBuffers.TextureCoordinates(uvs)
        descriptor.primitives = .triangles(indices)
        
        return try! MeshResource.generate(from: [descriptor])
    }
    
    private func Convert (tile: Int) -> [SIMD2<Float>] {
        let columns: Float = 3
        let rows: Float = 2
        let tileWidth = 1.0 / columns
        let tileHeight = 1.0 / rows
        
        let column = Float(tile % Int(columns))
        let rowFromTop = Float(tile / Int(columns))
        
        // RealityKit UV origin is bottom-left; convert from top-row indexing.
        let minU = column * tileWidth
        let maxU = minU + tileWidth
        let maxV = 1.0 - (rowFromTop * tileHeight)
        let minV = maxV - tileHeight
        
        return [
            SIMD2(minU, minV),
            SIMD2(maxU, minV),
            SIMD2(maxU, maxV),
            SIMD2(minU, maxV)
        ]
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {
        // Handle updates if controller state changes
    }
}
