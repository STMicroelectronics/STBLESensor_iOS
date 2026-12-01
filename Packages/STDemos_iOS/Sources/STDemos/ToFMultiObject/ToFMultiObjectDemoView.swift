//
//  ToFMultiObjectDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 12/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI

public struct ToFMultiObjectDemoView: View {
    
    @StateObject private var viewModel = ToFMultiObjectDemoViewModel()
    @State private var delegateHandler: ToFMultiObjectNodeBlueDelegateHandler?
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    public var body: some View {
        VStack(alignment: .center, spacing: 8) {
            Text("Use the switch to change the detection type")
                .font(.footnote)
                .padding(.top, 8)
                .foregroundColor(SUIColorLayout.primary.color)
            HStack(alignment: .center, spacing: 8) {
                Text("Object")
                    .font(.footnote)
                    .foregroundColor(SUIColorLayout.primary.color)
                Toggle(isOn: $viewModel.isPresenceDetectionModeActivated) {}
                    .tint(SUIColorLayout.primary.color)
                    .labelsHidden()
                Text("Presence")
                    .font(.footnote)
                    .foregroundColor(SUIColorLayout.primary.color)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                if viewModel.isPresenceDetectionModeActivated {
                    if(viewModel.numberOfPresencesFound > 0) {
                        Text("\(viewModel.numberOfPresencesFound) People Found")
                            .foregroundColor(SUIColorLayout.primary.color)
                        
                        HStack {
                            Spacer()
                            
                            Image("TOF_presence", bundle: STDemos.bundle)
                                .renderingMode(.template)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: .infinity)
                                .foregroundColor(SUIColorLayout.primary.color)
                            
                            Spacer()
                        }.frame(maxWidth: .infinity)
                        
                    } else {
                        Text("No Presence Found")
                            .foregroundColor(SUIColorLayout.primary.color)
                        HStack {
                            Spacer()
                            
                            Image("TOF_not_presence", bundle: STDemos.bundle)
                                .renderingMode(.template)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: .infinity)
                                .foregroundColor(SUIColorLayout.primary.color)
                            
                            Spacer()
                        }.frame(maxWidth: .infinity)
                        
                    }
                } else {
                    if(viewModel.numberOfObjectsFound > 0) {
                        HStack {
                            Image("TOF_objects", bundle: STDemos.bundle)
                                .renderingMode(.template)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 40, height: 40)
                                .foregroundColor(SUIColorLayout.primary.color)
                            
                            
                            if(viewModel.numberOfObjectsFound == 1) {
                                Text("1 Object Found")
                                    .foregroundColor(SUIColorLayout.primary.color)
                            } else {
                                Text("\(viewModel.numberOfObjectsFound) Objects Found")
                                    .foregroundColor(SUIColorLayout.primary.color)
                            }
                        }
                        
                        STMeasureSliderView(distance: Double(viewModel.objOne),
                                     title: "Obj 1",
                                     minValue: 0,
                                     maxValue: 4000,
                                     measureTitle: "Distance",
                                     unit: "mm")
                        
                        if(viewModel.numberOfObjectsFound > 1 ) {
                            STMeasureSliderView(distance: Double(viewModel.objTwo),
                                         title: "Obj 2",
                                         minValue: 0,
                                         maxValue: 4000,
                                         measureTitle: "Distance",
                                         unit: "mm")
                        }
                        
                        if(viewModel.numberOfObjectsFound > 2 ) {
                            STMeasureSliderView(distance: Double(viewModel.objThree),
                                         title: "Obj 3",
                                         minValue: 0,
                                         maxValue: 4000,
                                         measureTitle: "Distance",
                                         unit: "mm")
                        }
                        
                        if(viewModel.numberOfObjectsFound == 4 ) {
                            STMeasureSliderView(distance: Double(viewModel.objFour),
                                         title: "Obj 4",
                                         minValue: 0,
                                         maxValue: 4000,
                                         measureTitle: "Distance",
                                         unit: "mm")
                        }
                        
                        
                    } else {
                        HStack {
                            Image("TOF_search", bundle: STDemos.bundle)
                                .renderingMode(.template)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 40, height: 40)
                                .foregroundColor(SUIColorLayout.primary.color)
                            
                            Text("No Object Found")
                                .foregroundColor(SUIColorLayout.primary.color)
                            
                            Spacer()
                            
                        }.frame(maxWidth: .infinity)
                        
                    }
                }
                
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(8)
            .background(Color.white)
            .cornerRadius(8)
            .padding(8)
            .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            
            
        }
        .frame(maxWidth: .infinity)
        //.padding(.horizontal, 16)
        .onChange(of: viewModel.isPresenceDetectionModeActivated) { _,newValue in
            if newValue {
                delegateHandler?.sendToFCommand(ToFCommand.enablePresenceDetection)
            } else {
                delegateHandler?.sendToFCommand(ToFCommand.disablePresenceDetection)
            }
        }
        .onAppear {
            delegateHandler = ToFMultiObjectNodeBlueDelegateHandler(viewModel: viewModel,node: node)
            if let delegateHandler = delegateHandler {
                BlueManager.shared.addDelegate(delegateHandler)
            }
            
            //For setting the Initial Detection Mode
            if viewModel.isPresenceDetectionModeActivated {
                delegateHandler?.sendToFCommand(ToFCommand.enablePresenceDetection)
            } else {
                delegateHandler?.sendToFCommand(ToFCommand.disablePresenceDetection)
            }
        }
        .onDisappear {
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
        }
    }
}

class ToFMultiObjectNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: ToFMultiObjectDemoViewModel
    var node: Node
    
    init(viewModel: ToFMultiObjectDemoViewModel,node: Node) {
        self.viewModel = viewModel
        self.node = node
    }
    
    func sendToFCommand(_ command: ToFCommand) {
        if let tofMultiObjectFeature = node.characteristics.first(with: ToFMultiObjectFeature.self) {
            BlueManager.shared.sendCommand(
                FeatureCommand(
                    type: command,
                    data: command.payload
                ),
                to: node,
                feature: tofMultiObjectFeature
            )
            
        }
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
        case let sample as FeatureSample<ToFMultiObjectData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
