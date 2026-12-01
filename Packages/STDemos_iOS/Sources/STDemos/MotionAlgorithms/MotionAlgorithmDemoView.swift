//
//  MotionAlgorithmDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 06/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI
import STCore

extension Algorithm {
    func getImage() -> String {
        switch self {
        case .none:
            return "fitness_unknown"
        case .poseEstimation:
            return "motion_algo_pose_sitting"
        case .deskTypeDetection:
            return "motion_algo_desktop_standing"
        case .verticalContext:
            return "motion_algo_vertical_escalator"
            
        }
    }
}

extension VerticalContext {
    func getImage() -> String {
        switch self {
        case .unknown:
            return "fitness_unknown"
        case .floor:
            return "motion_algo_vertical_floor"
        case .upDown:
            return "motion_algo_vertical_updown"
        case .stairs:
            return "motion_algo_vertical_stairs"
        case .elevator:
            return "motion_algo_vertical_elevator"
        case .escalator:
            return "motion_algo_vertical_escalator"
            
        }
    }
}


extension PoseEstimation {
    func getImage() -> String {
        switch self {
        case .unknown:
            return "fitness_unknown"
        case .sitting:
            return "motion_algo_pose_sitting"
        case .standing:
            return "motion_algo_pose_standing"
        case .layingDown:
            return "motion_algo_pose_lying_down"
            
        }
    }
}


extension DeskTypeDetection {
    func getImage() -> String {
        switch self {
        case .unknown:
            return "fitness_unknown"
        case .sittingDesk:
            return "motion_algo_desktop_sitting"
        case .standingDesk:
            return "motion_algo_desktop_standing"
        }
    }
}


public struct MotionAlgorithmDemoView: View {
    
    @StateObject private var viewModel = MotionAlgorithmDemoViewModel()
    @State private var delegateHandler: MotionAlgorithmNodeBlueDelegateHandler?
    
    @State private var selectedAlgorithm: Algorithm = .none
    
    @State private var errorText: String? = nil
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    public var body: some View {
        
        let algorithm = viewModel.algorithm
        let verticalContext = viewModel.verticalContext
        let poseEstimation = viewModel.poseEstimation
        let deskTypeDetection = viewModel.deskTypeDetection
        
        VStack (alignment: .center) {
            HStack(alignment: .center, spacing: 8) {
                Text("Algorithm:")
                    .font(.title2)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
                    .padding(.leading, 16)
                
                Menu {
                    ForEach(Algorithm.allCases, id: \.self) { mode in
                        Button {
                            selectedAlgorithm = mode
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
                    Label(selectedAlgorithm.description, systemImage: "chevron.down")
                        .font(.title2)
                        .bold()
                        .foregroundColor(SUIColorLayout.primary.color)
                }
                
                Spacer()
            }
            .padding(.vertical, 24)
            
            switch selectedAlgorithm {
            case .none:
                Image(selectedAlgorithm.getImage(), bundle: .module)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 240, height: 240)
                    .foregroundColor(SUIColorLayout.primary.color)
                
                Text("----")
                    .font(.title2)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
                
            case .poseEstimation:
                Image(poseEstimation.getImage(), bundle: .module)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 240, height: 240)
                    .foregroundColor(SUIColorLayout.primary.color)
                
                Text(poseEstimation.description)
                    .font(.title2)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
                
            case .deskTypeDetection:
                Image(deskTypeDetection.getImage(), bundle: .module)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 240, height: 240)
                    .foregroundColor(SUIColorLayout.primary.color)
                
                Text(deskTypeDetection.description)
                    .font(.title2)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
                
            case .verticalContext:
                Image(verticalContext.getImage(), bundle: .module)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 240, height: 240)
                    .foregroundColor(SUIColorLayout.primary.color)
                
                Text(verticalContext.description)
                    .font(.title2)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
            }
            
            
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
        .onChange(of: selectedAlgorithm) { _, mode in
            delegateHandler?.sendMotionAlgorithmTypeCommand(mode)
            viewModel.resetResults()
        }
        .onChange(of: algorithm) { _, algo in
            if(selectedAlgorithm == .none) {
                if(algo != selectedAlgorithm) {
                    errorText = "The detection result is not valid for the selected Algoritm"
                } else {
                    errorText = nil
                }
            }
        }
        .onAppear {
            delegateHandler = MotionAlgorithmNodeBlueDelegateHandler(viewModel: viewModel, node: node)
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

class MotionAlgorithmNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: MotionAlgorithmDemoViewModel
    var node: Node
    
    init(viewModel: MotionAlgorithmDemoViewModel,node: Node) {
        self.viewModel = viewModel
        self.node = node
    }
    
    func sendMotionAlgorithmTypeCommand(_ command: Algorithm) {
        if let motionAlgorithmFeature = node.characteristics.first(with: MotionAlgorithmFeature.self) {
            
            BlueManager.shared.sendCommand(
                FeatureCommand(
                    type: command,
                    data: command.payload
                ),
                to: node,
                feature: motionAlgorithmFeature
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
        case let sample as FeatureSample<MotionAlgorithmData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
