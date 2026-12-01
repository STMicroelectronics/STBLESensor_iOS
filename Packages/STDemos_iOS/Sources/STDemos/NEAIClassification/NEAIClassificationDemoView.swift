//
//  NEAIClassificationDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 18/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI
import STCore

public struct NEAIClassificationDemoView: View {
    
    @StateObject private var viewModel = NEAIClassificationDemoViewModel()
    @State private var delegateHandler: NEAIClassificationNodeBlueDelegateHandler?
    
    @State private var commandsExpanded = true
    @State private var showAlert = false
    @State private var messageAlert: String = ""
    
    @State private var askIfForceStartCommand = false
    @State private var showAllClasses = false
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    private var isAnimatingLogo: Bool {
        viewModel.phaseData == .CLASSIFICATION
    }
    
    private var isResourceBusy: Bool {
        viewModel.phaseData == .BUSY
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
                        
                        Button {
                            messageAlert = "Stop Classification"
                            showAlert = true
                            writeStopClassificationCommand()
                        } label: {
                            Text("STOP")
                                .padding(8)
                                .foregroundColor(.white)
                                .background(viewModel.phaseData != .CLASSIFICATION ? SUIColorLayout.stGray3.color : SUIColorLayout.primary.color)
                                .cornerRadius(8)
                        }.disabled(viewModel.phaseData != .CLASSIFICATION)
                        
                        Spacer()
                        
                        Button {
                            if isResourceBusy {
                                //if the phase is == Busy... open dialog for asking what to do..
                                askIfForceStartCommand = true
                                
                            } else {
                                messageAlert = "Start Classification"
                                showAlert = true
                                writeStartClassificationCommand()
                            }
                        } label: {
                            Text("START")
                                .padding(8)
                                .foregroundColor(.white)
                                .background(viewModel.phaseData == .CLASSIFICATION ? SUIColorLayout.stGray3.color : SUIColorLayout.primary.color)
                                .cornerRadius(8)
                        }.disabled(viewModel.phaseData == .CLASSIFICATION)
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
                
                if let stateData = viewModel.stateValue {
                    if(stateData == .NULL) {
                        Text("---")
                    } else {
                        Text(stateData.description)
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
                
                Text("Show all classes")
                    .font(.footnote)
                    .foregroundColor(SUIColorLayout.primary.color)
                Toggle(isOn: $showAllClasses) {}
                    .tint(SUIColorLayout.primary.color)
                    .labelsHidden()
                
            }.frame(maxWidth: .infinity, alignment: .trailing)
            
            if showAllClasses {
                if let probValue = viewModel.prob1Value {
                    NEAIClassification1ClassProgressView(mostProbableClassValue: viewModel.mostProbableClassValue, classNum: 1, probValue: probValue)
                }
                if let probValue = viewModel.prob2Value {
                    NEAIClassification1ClassProgressView(mostProbableClassValue: viewModel.mostProbableClassValue, classNum: 2, probValue: probValue)
                }
                if let probValue = viewModel.prob3Value {
                    NEAIClassification1ClassProgressView(mostProbableClassValue: viewModel.mostProbableClassValue, classNum: 3, probValue: probValue)
                }
                if let probValue = viewModel.prob4Value {
                    NEAIClassification1ClassProgressView(mostProbableClassValue: viewModel.mostProbableClassValue, classNum: 4, probValue: probValue)
                }
                if let probValue = viewModel.prob5Value {
                    NEAIClassification1ClassProgressView(mostProbableClassValue: viewModel.mostProbableClassValue, classNum: 5, probValue: probValue)
                }
                if let probValue = viewModel.prob6Value {
                    NEAIClassification1ClassProgressView(mostProbableClassValue: viewModel.mostProbableClassValue, classNum: 6, probValue: probValue)
                }
                if let probValue = viewModel.prob7Value {
                    NEAIClassification1ClassProgressView(mostProbableClassValue: viewModel.mostProbableClassValue, classNum: 7, probValue: probValue)
                }
                if let probValue = viewModel.prob8Value {
                    NEAIClassification1ClassProgressView(mostProbableClassValue: viewModel.mostProbableClassValue, classNum: 8, probValue: probValue)
                }
                
            } else {
                Text("Most Probable Class")
                    .bold()
                    .foregroundColor(SUIColorLayout.secondary.color)
                
                if let mostProbableClassValue = viewModel.mostProbableClassValue {
                    Text("\(mostProbableClassValue)")
                        .font(.title)
                        .bold()
                        .foregroundColor(SUIColorLayout.primary.color)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
        }
    }
    
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            Spacer().frame(height: 16)
            
            logoView
            
            
            if let modeValue = viewModel.modeValue {
                Text(fromModeToTitle(mode: modeValue))
                    .font(.title3)
                    .foregroundColor(SUIColorLayout.primary.color)
                    .frame(maxWidth: .infinity, alignment: .center)
            } else {
                Text("NEAI Classification")
                    .font(.title3)
                    .foregroundColor(SUIColorLayout.primary.color)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            
            commandsView
            
            AIEngineView
            
            if viewModel.phaseData == .CLASSIFICATION {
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
                messageAlert = "Start Classification"
                showAlert = true
                writeStartClassificationCommand()
                askIfForceStartCommand = false
            }
        } message: {
            Text("Resources are busy with another process. Do you want to stop it and start NEAI-Classification anyway?")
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
        .onAppear {
            delegateHandler = NEAIClassificationNodeBlueDelegateHandler(viewModel: viewModel,node: node)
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
    
    private func writeStopClassificationCommand() {
        delegateHandler?.sendNEAICommand(NEAIClassificationCommand.stop)
    }
    
    private func writeStartClassificationCommand() {
        delegateHandler?.sendNEAICommand(NEAIClassificationCommand.start)
    }
    
    
    private func fromModeToTitle(mode: NEAIClassModeType) -> String {
        return switch mode {
        case .ONE_CLASS:
            "1-Class"
        case .N_CLASS:
            "N-Classes"
        default:
            "Something Wrong"
        }
    }
}

class NEAIClassificationNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: NEAIClassificationDemoViewModel
    let node: Node
    
    init(viewModel: NEAIClassificationDemoViewModel,node: Node) {
        self.viewModel = viewModel
        self.node = node
    }
    
    func sendNEAICommand(_ command: NEAIClassificationCommand) {
        if let neaiFeature = node.characteristics.first(with: NEAIClassificationFeature.self) {
            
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
        case let sample as FeatureSample<NEAIClassificationData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
