//
//  NEAIAnomalyDetectionDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 17/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI
import STCore

public struct NEAIAnomalyDetectionDemoView: View {
    
    @StateObject private var viewModel = NEAIAnomalyDetectionDemoViewModel()
    @State private var delegateHandler: NEAIAnomalyDetectionNodeBlueDelegateHandler?
    
    @State private var commandsExpanded = true
    @State private var learningSwitch = false
    @State private var showAlert = false
    @State private var messageAlert: String = ""
    
    @State private var askIfForceStartCommand = false
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    private var isAnimatingLogo: Bool {
        viewModel.phaseData == .LEARNING || viewModel.phaseData == .DETECTION
    }
    
    private var isResourceBusy: Bool {
        viewModel.phaseData == .BUSY
    }
    
    private func isLearningSwitchOn(for phase: PhaseType?) -> Bool {
        phase == .IDLE_TRAINED || phase == .DETECTION
    }
    
    @ViewBuilder
    private var logoView: some View {
        HStack {
            
            if isAnimatingLogo {
                AnimatedImageView(gifName: "NEAILogoWhite", contentMode: .scaleAspectFit)
                    .frame(width: 64, height: 64)
            } else {
                Image("NEAI_logo", bundle: .module)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
                    .foregroundColor(SUIColorLayout.primary.color)
            }
        }.frame(maxWidth: .infinity,alignment: .center)
    }
    
    @ViewBuilder
    private var commandsView: some View {
        VStack(alignment: .center, spacing: 8) {
            HStack {
                Image("NEAI_gear", bundle: .module)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .rotationEffect(.degrees(90))
                    .foregroundColor(SUIColorLayout.primary.color)
                
                Text("NEAI Commands")
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
                
                Spacer()
                Image(systemName: commandsExpanded ? "chevron.up" : "chevron.down")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(SUIColorLayout.primary.color)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            commandsExpanded.toggle()
                        }
                    }
            }
            .padding(.top, 8)
            .frame(maxWidth: .infinity)
            
            if commandsExpanded {
                VStack(spacing: 8) {
                    if isResourceBusy {
                        Text("Resource busy")
                            .bold()
                            .foregroundColor(SUIColorLayout.yellowWarning.color)
                    }
                    
                    HStack(alignment: .center, spacing: 8) {
                        Text("Learning")
                            .font(.footnote)
                            .foregroundColor(SUIColorLayout.primary.color)
                        Toggle(isOn: $learningSwitch) {}
                            .tint(SUIColorLayout.primary.color)
                            .labelsHidden()
                        Text("Detecting")
                            .font(.footnote)
                            .foregroundColor(SUIColorLayout.primary.color)
                    }
                    
                    HStack(alignment: .center, spacing: 8) {
                        Button {
                            writeResetLearningCommand()
                            messageAlert = "Reset DONE"
                            showAlert = true
                        } label: {
                            Text("RESET KNOWLEDGE")
                                .padding(8)
                                .foregroundColor(.white)
                                .background(viewModel.phaseData != PhaseType.IDLE_TRAINED ? SUIColorLayout.stGray3.color : SUIColorLayout.yellowWarning.color)
                                .cornerRadius(8)
                        }.disabled(viewModel.phaseData != PhaseType.IDLE_TRAINED)
                        
                        Spacer()
                        
                        Button {
                            if isResourceBusy {
                                //if the phase is == Busy... open dialog for asking what to do..
                                askIfForceStartCommand = true
                                
                            } else {
                                if (viewModel.phaseData == PhaseType.LEARNING ||
                                    viewModel.phaseData == PhaseType.DETECTION
                                ) {
                                    writeStopCommand()
                                } else {
                                    if (learningSwitch) {
                                        messageAlert = "Start Detection"
                                        showAlert = true
                                        writeDetectionCommand()
                                    } else {
                                        messageAlert = "Start Learning"
                                        showAlert = true
                                        writeLearningCommand()
                                    }
                                }
                            }
                        } label: {
                            Text(((viewModel.phaseData != PhaseType.LEARNING) && (viewModel.phaseData != PhaseType.DETECTION)) ? "START" : "STOP")
                                .padding(8)
                                .foregroundColor(.white)
                                .background(SUIColorLayout.primary.color)
                                .cornerRadius(8)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    
                    
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity)
        .animation(.easeInOut(duration: 0.25), value: commandsExpanded)
    }
    
    @ViewBuilder
    private var AIEngineView: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            Divider()
            
            Text("AI Enginge")
                .bold()
                .foregroundColor(SUIColorLayout.secondary.color)
            
            HStack {
                Text("Phase: ")
                    .bold()
                
                if let phaseData = viewModel.phaseData {
                    if(phaseData == .NULL) {
                        Text("---")
                    } else {
                        Text(phaseData.description)
                    }
                } else {
                    Text("---")
                }
                
            }.padding(.leading, 16)
            
            HStack {
                Text("State: ")
                    .bold()
                
                if let stateData = viewModel.stateData {
                    if(stateData == .NULL) {
                        Text("---")
                    } else {
                        Text(stateData.description)
                    }
                } else {
                    Text("---")
                }
                
            }.padding(.leading, 16)
            
            HStack {
                Text("Progress: ")
                    .bold()
                
                if let phaseProgressData = viewModel.phaseProgressData {
                    if(phaseProgressData == 255) {
                        Text("---")
                    } else {
                        Text("\(phaseProgressData)%")
                        ProgressView(value: Double(phaseProgressData)/100.0)
                    }
                } else {
                    Text("---")
                }
                
            }.padding(.leading, 16)
            
        }.frame(maxWidth: .infinity)
    }
    
    @ViewBuilder
    private var ResultView: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            Divider()
            
            Text("Results")
                .bold()
                .foregroundColor(SUIColorLayout.secondary.color)
            
            HStack {
                
                Image(viewModel.statusData == StatusType.NORMAL ? "NEAI_good" : "NEAI_warning", bundle: .module)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 32, height: 32)
                
                Text("Status: ")
                    .bold()
                
                if let statusData = viewModel.statusData {
                    if(statusData == .NULL) {
                        Text("---")
                    } else {
                        Text(statusData.description)
                    }
                } else {
                    Text("---")
                }
                
            }.padding(.leading, 16)
            
            HStack {
                
                Spacer().frame(width: 40)
                
                Text("Similarity: ")
                    .bold()
                
                if let similarityData = viewModel.similarityData {
                    if(similarityData == 255) {
                        Text("---")
                    } else {
                        Text("\(similarityData)%")
                        ProgressView(value: Double(similarityData)/100.0)
                    }
                } else {
                    Text("---")
                }
                
            }.padding(.leading, 16)
        }
    }
    
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            Spacer().frame(height: 16)
            
            logoView
            
            Text("Anomaly Detection")
                .font(.title3)
                .foregroundColor(SUIColorLayout.primary.color)
                .frame(maxWidth: .infinity, alignment: .center)
            
            commandsView
            
            AIEngineView
            
            if viewModel.phaseData == PhaseType.DETECTION {
                ResultView
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
        .alert("WARNING!", isPresented: $askIfForceStartCommand) {
            Button("CANCEL", role: .cancel) {
                askIfForceStartCommand = false
            }
            Button("OK", role: .destructive) {
                if (learningSwitch) {
                    messageAlert = "Start Detection"
                    showAlert = true
                    writeDetectionCommand()
                } else {
                    messageAlert = "Start Learning"
                    showAlert = true
                    writeLearningCommand()
                }
                askIfForceStartCommand = false
            }
        } message: {
            Text("Resources are busy with another process. Do you want to stop it and start NEAI-Anomaly Detection anyway?")
        }
        .overlay(alignment: .bottom) {
            if showAlert {
                Text(messageAlert)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(SUIColorLayout.background.color)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(SUIColorLayout.primary.color.opacity(0.3), lineWidth: 2)
                    )
                    .padding(.horizontal, 32)
                    .padding(.bottom, 32)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: showAlert)
        .onChange(of: showAlert) { _, newValue in
            if showAlert {
                Task {
                    // Wait for 3 seconds
                    try? await Task.sleep(for: .seconds(3))
                    
                    // Execute on the main actor
                    await MainActor.run {
                        showAlert = false
                    }
                }
            }
        }
        .onChange(of: viewModel.phaseData) { _, newPhase in
            self.learningSwitch = isLearningSwitchOn(for: newPhase)
        }
        .onAppear {
            delegateHandler = NEAIAnomalyDetectionNodeBlueDelegateHandler(viewModel: viewModel,node: node)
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
    
    private func writeResetLearningCommand() {
        delegateHandler?.sendNEAICommand(NEAIAnomalyDetectionCommand.resetKnowledge)
    }
    
    private func writeStopCommand() {
        delegateHandler?.sendNEAICommand(NEAIAnomalyDetectionCommand.stop)
    }
    
    private func writeDetectionCommand() {
        delegateHandler?.sendNEAICommand(NEAIAnomalyDetectionCommand.detection)
    }
    
    private func writeLearningCommand() {
        delegateHandler?.sendNEAICommand(NEAIAnomalyDetectionCommand.learning)
    }
}

class NEAIAnomalyDetectionNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: NEAIAnomalyDetectionDemoViewModel
    let node: Node
    
    init(viewModel: NEAIAnomalyDetectionDemoViewModel,node: Node) {
        self.viewModel = viewModel
        self.node = node
    }
    
    func sendNEAICommand(_ command: NEAIAnomalyDetectionCommand) {
        if let neaiFeature = node.characteristics.first(with: NEAIAnomalyDetectionFeature.self) {
            
            BlueManager.shared.sendCommand(
                FeatureCommand(
                    type: command,
                    data: command.payload
                ),
                to: node,
                feature: neaiFeature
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
        case let sample as FeatureSample<NEAIAnomalyDetectionData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
