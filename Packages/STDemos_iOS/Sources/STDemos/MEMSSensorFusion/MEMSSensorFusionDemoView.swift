//
//  MEMSSensorFusionDemoView.swift
//
//  Copyright (c) 2026 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import SwiftUI
import STBlueSDK
import STUI
import STCore

public struct MEMSSensorFusionDemoView: View {
    @StateObject private var viewModel: MEMSSensorFusionDemoViewModel
    @State private var delegateHandler: MEMSSensorFusionBlueDelegateHandler?
    
    
    let node: Node
    
    public init(node: Node) {
        self.node = node        
        _viewModel = StateObject(wrappedValue: MEMSSensorFusionDemoViewModel(node: node))
    }
    
    public var body: some View {
        VStack(spacing: 12) {
            // RealityKit View
            CubeContainerView(controller: viewModel.cubeController)
                .edgesIgnoringSafeArea(.all)
            
            Spacer()
            
            if viewModel.hasProximityFeature {
                Text(viewModel.proximityEnabled ? viewModel.proximityText : "")
                    .frame(maxWidth: .infinity)
                    .font(.body)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            HStack {
                Button("Reset", systemImage: "dot.scope", action:{
                    viewModel.requestReset()
                })
                .foregroundColor(SUIColorLayout.systemWhite.color)
                .background(SUIColorLayout.primary.color)
                .buttonStyle(.borderedProminent)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                
                
                
                Spacer()
                
                if viewModel.hasProximityFeature {
                    Button {
                        viewModel.toggleProximity()
                    } label: {
                        Image(viewModel.proximityEnabled ? "ProximityOn.png" : "ProximityOff", bundle: STDemos.bundle)
                            .renderingMode(.template)
                    }
                }
                
                Spacer()
                
                Button {
                    delegateHandler?.resetCalibration()
                } label: {
                    Image("calibration", bundle: STDemos.bundle)
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 80, height: 32)
                        .foregroundColor(
                            viewModel.calibrationStatus == .configured
                            ? SUIColorLayout.green.color
                            : SUIColorLayout.primary.color
                        )
                }
            }
            .foregroundColor(SUIColorLayout.primary.color)
            .padding(.horizontal, 16)
            
            //Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding([.top,.bottom], 16)
        .onAppear {
            
            delegateHandler = MEMSSensorFusionBlueDelegateHandler(viewModel: viewModel, node: node)
            
            if (node.hasDebugConsole) {
                if let bleChar = BlueManager.shared.getTermCharacteristic(to: node) {
                    BlueManager.shared.enableNofitications(for: node, characteristic: bleChar)
                }
            }
            
            if let delegateHandler = delegateHandler {
                BlueManager.shared.addDelegate(delegateHandler)
                delegateHandler.getCalibration()
            }
        }
        .onDisappear {
            if(node.hasDebugConsole){
                if let bleChar = BlueManager.shared.getTermCharacteristic(to: node) {
                    BlueManager.shared.disableNotifications(for: node, characteristic: bleChar)
                }
            }
            
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
        }
        .sheet(isPresented: $viewModel.isShowingCalibrationHint) {
            CompassCalibrationView()
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $viewModel.isShowingResetSheet) {
            VStack(spacing: 16) {
                if let image = viewModel.resetImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 220)
                }
                
                Text(viewModel.resetMessage)
                    .multilineTextAlignment(.center)
                
                Button {
                    viewModel.confirmReset()
                } label: {
                    Text("Done")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .foregroundColor(.white)
                        .background(SUIColorLayout.primary.color)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
            }
            .padding(24)
            .presentationDetents([.medium])
        }
        .alert("Free Fall", isPresented: Binding(
            get: { viewModel.freeFallMessage != nil },
            set: { value in
                if !value {
                    viewModel.freeFallMessage = nil
                }
            }
        )) {
            Button(Localizer.Common.ok.localized, role: .cancel) {
                viewModel.freeFallMessage = nil
            }
        } message: {
            Text(viewModel.freeFallMessage ?? "")
        }
    }
}

final class MEMSSensorFusionBlueDelegateHandler: NSObject, BlueDelegate {
    
    private let viewModel: MEMSSensorFusionDemoViewModel
    private var node: Node
    
    
    init(viewModel: MEMSSensorFusionDemoViewModel,node: Node) {
        self.viewModel = viewModel
        self.node = node
    }
    
    func manager(_ manager: BlueManager, discoveringStatus isDiscovering: Bool) {}
    func manager(_ manager: BlueManager, didDiscover node: Node) {}
    func manager(_ manager: BlueManager, didRemoveDiscovered nodes: [Node]) {}
    func manager(_ manager: BlueManager, didChangeStateFor node: Node) {}
    
    
    func manger(_ service: BlueManager, receivedDebugConsoleDataFor node: Node, data: Data) {
        guard let text = String(bytes: data, encoding: .isoLatin1) else { return }
        viewModel.calibrationStatus = text.decodeCalibrationStatus()
        if(viewModel.calibrationStatus == .configured){
            viewModel.isShowingCalibrationHint = false
        }
    }
    
    func manager(_ manager: BlueManager, didReceiveCommandResponseFor node: Node, feature: Feature, response: FeatureCommandResponse) {
        
        if feature.type.mask == response.featureMask,
           let response = response as? AutoConfigurationCommandResponse {
            Logger.debug(text: "\(response.description) (\(response.data.extractUInt8(fromOffset: 0)))")
            Logger.debug(text: "\(response.status == .configured ? "CONFIGURED" : "NOT CONFIGURED")")
            viewModel.calibrationStatus = response.status
        }
    }
    
    func manager(_ manager: BlueManager,
                 didUpdateValueFor node: Node,
                 feature: Feature,
                 sample: AnyFeatureSample?) {
        viewModel.update(with: sample)
    }
    
    func resetCalibration() {
        viewModel.calibrationStatus = .notConfigured
        viewModel.isShowingCalibrationHint = true
        
        if let feature = node.characteristics.features(with: Demo.compass.features).first {
            if(BlueManager.shared.sendCommand(FeatureCommand(type: AutoConfigurationCommand.start,
                                                             data: AutoConfigurationCommand.start.payload),
                                              to: node,
                                              feature: feature) == false) {
                //if there is not the configuration feature... try to send to Debug Console
                viewModel.sendCommandOnDebugConsole("startMagnCalib")
            }
        }
    }
    
    func getCalibration() {
        if let feature = node.characteristics.features(with: Demo.compass.features).first {
            if(BlueManager.shared.sendCommand(FeatureCommand(type: AutoConfigurationCommand.get,
                                                             data: AutoConfigurationCommand.get.payload),
                                              to: node,
                                              feature: feature) == false) {
                //if there is not the configuration feature... try to send to Debug Console
                viewModel.sendCommandOnDebugConsole("getMagnCalibStatus")
            }
        }
    }
}
