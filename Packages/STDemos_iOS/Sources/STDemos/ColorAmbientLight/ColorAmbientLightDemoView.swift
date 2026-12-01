//
//  ColorAmbientLightDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 13/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI

public struct ColorAmbientLightDemoView: View {
    
    @StateObject private var viewModel = ColorAmbientLightDemoViewModel()
    @State private var delegateHandler: ColorAmbientLightNodeBlueDelegateHandler?
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            if (viewModel.lux == nil) && (viewModel.cct == nil) && (viewModel.uvIndex == nil) {
                Text("Waiting Data...")
                    .font(.title)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            } else {
                
                Spacer().frame(height: 8)
                
                if let lux = viewModel.lux {
                    STMeasureSliderView(distance: Double(lux),
                                        title: "Lux",
                                        minValue: 0,
                                        maxValue: 400000,
                                        measureTitle: "Value",
                                        unit: "Lux")
                }
                
                if let cct = viewModel.cct {
                    STMeasureSliderView(distance: Double(cct),
                                        title: "Correlated Color Temperature",
                                        minValue: 0,
                                        maxValue: 20000,
                                        measureTitle: "Value",
                                        unit: "K")
                }
                
                if let uvIndex = viewModel.uvIndex {
                    STMeasureSliderView(distance: Double(uvIndex),
                                        title: "UV Index",
                                        minValue: 0,
                                        maxValue: 12,
                                        measureTitle: "Value",
                                        unit: nil)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            delegateHandler = ColorAmbientLightNodeBlueDelegateHandler(viewModel: viewModel)
            if let delegateHandler = delegateHandler {
                BlueManager.shared.addDelegate(delegateHandler)
            }
        }
        .onDisappear {
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
        }
    }
}

class ColorAmbientLightNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: ColorAmbientLightDemoViewModel
    
    init(viewModel: ColorAmbientLightDemoViewModel) {
        self.viewModel = viewModel
    }
    
    func manager(_ manager: BlueManager, discoveringStatus isDiscovering: Bool) {}
    func manager(_ manager: BlueManager, didDiscover node: Node) {}
    func manager(_ manager: BlueManager, didRemoveDiscovered nodes: [Node]) {}
    
    func manager(_ manager: BlueManager, didChangeStateFor node: Node) {}
    
    func manager(_ manager: BlueManager, didReceiveCommandResponseFor node: Node, feature: Feature, response: FeatureCommandResponse) {}
    func manger(_ service: BlueManager, receivedDebugConsoleDataFor node: Node, data: Data) {}
    func manager(_ manager: BlueManager, didUpdateValueFor node: Node, feature: Feature, sample: AnyFeatureSample?) {
        guard let sample = sample else { return }
        switch sample {
        case let sample as FeatureSample<ColorAmbientLightData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
