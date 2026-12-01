//
//  AudioSourceLocalizationDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 13/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI

public struct AudioSourceLocalizationDemoView: View {
    
    @StateObject private var viewModel = AudioSourceLocalizationDemoViewModel()
    @State private var delegateHandler: AudioSourceLocalizationNodeBlueDelegateHandler?
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Use the switch to change the Sensitivity")
                .font(.footnote)
                .padding(.top, 8)
                .foregroundColor(SUIColorLayout.primary.color)
                .frame(maxWidth: .infinity, alignment: .center)
            HStack(alignment: .center, spacing: 8) {
                Text("High")
                    .font(.footnote)
                    .foregroundColor(SUIColorLayout.primary.color)
                Toggle(isOn: $viewModel.lowSensitivity) {}
                    .tint(SUIColorLayout.primary.color)
                    .labelsHidden()
                Text("Low")
                    .font(.footnote)
                    .foregroundColor(SUIColorLayout.primary.color)
            }.frame(maxWidth: .infinity, alignment: .center)
            
            
            if let angle = viewModel.angle {
                Text("Angle: \(angle)°")
                    .font(.title)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
                    .padding(.top,32)
                    .padding(.bottom,8)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            
            ZStack(alignment: .center) {
                if let image = getBoardSchemaImage(baseOnNodeType: node.type) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                }
                
                if viewModel.angle == nil {
                    Text("Waiting Data...")
                        .font(.title)
                        .bold()
                        .foregroundColor(SUIColorLayout.primary.color)
                } else {
                    Image("source_localization_needle", bundle: STDemos.bundle)
                        .resizable()
                        .scaledToFit()
                        .rotationEffect(Angle(degrees: Double(viewModel.angle!)))
                        .frame(maxWidth: .infinity)
                }
                
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(32)
        }
        .frame(maxWidth: .infinity)
        .onChange(of: viewModel.lowSensitivity) { _, newValue in
            if newValue {
                delegateHandler?.sendDirectionOfArrivalCommand(DirectionOfArrivalCommand.changeSensitivity(sentivity: .lowSensitivity))
            } else {
                delegateHandler?.sendDirectionOfArrivalCommand(DirectionOfArrivalCommand.changeSensitivity(sentivity: .highSensitivity))
            }
            
        }
        .onAppear {
            delegateHandler = AudioSourceLocalizationNodeBlueDelegateHandler(viewModel: viewModel, node: node)
            if let delegateHandler = delegateHandler {
                BlueManager.shared.addDelegate(delegateHandler)
            }
            
            //For setting the Initial Detection Mode
            if viewModel.lowSensitivity {
                delegateHandler?.sendDirectionOfArrivalCommand(DirectionOfArrivalCommand.changeSensitivity(sentivity: .lowSensitivity))
            } else {
                delegateHandler?.sendDirectionOfArrivalCommand(DirectionOfArrivalCommand.changeSensitivity(sentivity: .highSensitivity))
            }
        }
        .onDisappear {
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
        }
    }
    
    private func getBoardSchemaImage(baseOnNodeType nodeType: NodeType) -> UIImage? {
        let schemaImageName = nodeType.schemaImageName
        return UIImage(named: schemaImageName, in: STUI.bundle, compatibleWith: nil)
    }
}

class AudioSourceLocalizationNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: AudioSourceLocalizationDemoViewModel
    var node: Node
    
    init(viewModel: AudioSourceLocalizationDemoViewModel, node: Node) {
        self.viewModel = viewModel
        self.node = node
    }
    
    func sendDirectionOfArrivalCommand(_ command: DirectionOfArrivalCommand) {
        if let feature = node.characteristics.first(with: DirectionOfArrivalFeature.self) {
            BlueManager.shared.sendCommand(
                FeatureCommand(
                    type: command,
                    data: command.payload
                ),
                to: node,
                feature: feature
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
        case let sample as FeatureSample<DirectionOfArrivalData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
