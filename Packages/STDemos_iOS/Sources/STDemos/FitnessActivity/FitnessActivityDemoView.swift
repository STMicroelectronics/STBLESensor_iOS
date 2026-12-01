//
//  FitnessActivityDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 05/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI
import STCore

extension FitnessActivityType {
    func getImage() -> String {
        switch self {
        case .noActivity:
            return "fitness_unknown"
        case .bicepCurl:
            return "fitness_bicep_curl"
        case .squat:
            return "fitness_squat"
        case .pushUp:
            return "fitness_push_up"
            
        }
    }
    
    func getRepsString() -> String {
        switch self {
        case .noActivity:
            return "---"
        default:
            return self.description
        }
    }
}

public struct FitnessActivityDemoView: View {
    
    @StateObject private var viewModel = FitnessActivityDemoViewModel()
    @State private var delegateHandler: FitnessActivityNodeBlueDelegateHandler?
    
    @State private var selectedDemoMode: FitnessActivityType = .noActivity
    
    @State private var errorText: String? = nil
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    public var body: some View {
        
        let activityType = viewModel.activityType
        let activityCounter =  viewModel.activityCounter
        
        VStack (alignment: .center) {
            HStack(alignment: .center, spacing: 8) {
                Text("Activity:")
                    .font(.title2)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
                    .padding(.leading, 16)
                
                Menu {
                    ForEach(FitnessActivityType.allCases, id: \.self) { mode in
                        Button {
                            selectedDemoMode = mode
                        } label: {
                            Label {
                                Text(mode.description)
                            } icon: {
                                Image(mode.getImage(), bundle: .module)
                                    .renderingMode(.template)
                                    .foregroundColor(SUIColorLayout.primary.color)
                            }
                        }
                    }
                } label: {
                    Label(selectedDemoMode.description, systemImage: "chevron.down")
                        .font(.title2)
                        .bold()
                        .foregroundColor(SUIColorLayout.primary.color)
                }
                
                Spacer()
            }
            .padding(.vertical, 24)
            
            Image(selectedDemoMode.getImage(), bundle: .module)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 240, height: 240)
                .foregroundColor(SUIColorLayout.primary.color)
            
            HStack {
                Text("\(activityCounter)")
                    .font(.title2)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
                    .contentTransition(.numericText(value: Double(activityCounter)))
                    .animation(.easeInOut(duration: 0.3), value: activityCounter)
                Text(" \(activityType.getRepsString())")
                    .font(.title2)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
            }.padding(.vertical, 16)
            
            Spacer()
            
            if let errorText = errorText {
                Text(errorText)
                    .font(.title3)
                    .bold()
                    .foregroundColor(SUIColorLayout.red.color)
            }
            
            Spacer()
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onChange(of: selectedDemoMode) { _, mode in
            delegateHandler?.sendActivityTypeCommand(mode)
        }
        .onChange(of: activityType) { _, mode in
            // if(selectedDemoMode == .noActivity) {
            if(mode != selectedDemoMode) {
                errorText = "The reported activity is different from the selected one"
            } else {
                errorText = nil
            }
            // }
        }
        .onAppear {
            delegateHandler = FitnessActivityNodeBlueDelegateHandler(viewModel: viewModel, node: node)
            if let delegateHandler = delegateHandler {
                BlueManager.shared.addDelegate(delegateHandler)
            }
            // Sync selectedDemoMode with viewModel.activityType on initial appear
            if selectedDemoMode == .noActivity {
                selectedDemoMode = viewModel.activityType
            }
        }
        .onDisappear {
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
        }
    }
}

class FitnessActivityNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: FitnessActivityDemoViewModel
    var node: Node
    
    init(viewModel: FitnessActivityDemoViewModel,node: Node) {
        self.viewModel = viewModel
        self.node = node
    }
    
    func sendActivityTypeCommand(_ command: FitnessActivityType) {
        if let fitnessActivityFeature = node.characteristics.first(with: FitnessActivityFeature.self) {
            
            BlueManager.shared.sendCommand(
                FeatureCommand(
                    type: command,
                    data: command.payload
                ),
                to: node,
                feature: fitnessActivityFeature
            )
            
            Logger.debug(text: command.description)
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
        case let sample as FeatureSample<FitnessActivityData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
