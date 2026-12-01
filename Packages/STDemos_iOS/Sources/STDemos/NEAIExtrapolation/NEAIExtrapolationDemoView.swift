//
//  NEAIExtrapolationDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 18/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI
import STCore

public struct NEAIExtrapolationDemoView: View {
    
    @StateObject private var viewModel = NEAIExtrapolationDemoViewModel()
    @State private var delegateHandler: NEAIAExtrapolationNodeBlueDelegateHandler?
    
    @State private var commandsExpanded = true
    @State private var showAlert = false
    @State private var messageAlert: String = ""
    
    @State private var askIfForceStartCommand = false
    @State private var showDemoModeAlert = false
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    private var isAnimatingLogo: Bool {
        viewModel.phaseValue == .EXTRAPOLATION
    }
    
    private var isResourceBusy: Bool {
        viewModel.phaseValue == .BUSY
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
                            messageAlert = "Stop Extrapolation"
                            showAlert = true
                            writeStopCommand()
                        } label: {
                            Text("STOP")
                                .padding(8)
                                .foregroundColor(.white)
                                .background(viewModel.phaseValue != .EXTRAPOLATION ? SUIColorLayout.stGray3.color : SUIColorLayout.primary.color)
                                .cornerRadius(8)
                        }.disabled(viewModel.phaseValue != .EXTRAPOLATION)
                        
                        Spacer()
                        
                        Button {
                            if isResourceBusy {
                                //if the phase is == Busy... open dialog for asking what to do..
                                askIfForceStartCommand = true
                                
                            } else {
                                messageAlert = "Start Extrapolation"
                                showAlert = true
                                writeStartCommand()
                            }
                        } label: {
                            Text("START")
                                .padding(8)
                                .foregroundColor(.white)
                                .background(viewModel.phaseValue == .EXTRAPOLATION ? SUIColorLayout.stGray3.color : SUIColorLayout.primary.color)
                                .cornerRadius(8)
                        }.disabled(viewModel.phaseValue == .EXTRAPOLATION)
                    }
                    .frame(maxWidth: .infinity)
                    
                    if let stub = viewModel.stub {
                        if stub {
                            HStack (alignment: .center) {
                                Button {
                                    showDemoModeAlert = true
                                } label: {
                                    HStack(alignment: .center, spacing: 4) {
                                        Image(systemName: "info.circle.fill")
                                            .renderingMode(.template)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 24, height: 24)
                                            .foregroundColor(SUIColorLayout.systemWhite.color)
                                        
                                        Text("Demo Mode")
                                    }.padding(8)
                                        .foregroundColor(.white)
                                        .background(SUIColorLayout.yellowWarning.color)
                                        .cornerRadius(8)
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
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
                
                if let phaseData = viewModel.phaseValue {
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
            
            Text("Target:")
                .bold()
            
            if let target = viewModel.target, let unit = viewModel.unit {
                Text("\(target) [\(unit)]")
                    .font(.title)
                    .frame(maxWidth: .infinity, alignment: .center)
            } else {
                Text("---")
                    .font(.title)
                    .frame(maxWidth: .infinity, alignment: .center)
                
            }
            
        }
    }
    
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            Spacer().frame(height: 16)
            
            logoView
            
            Text("NEAI Extrapolation")
                .font(.title3)
                .foregroundColor(SUIColorLayout.primary.color)
                .frame(maxWidth: .infinity, alignment: .center)
            
            commandsView
            
            AIEngineView
            
            if viewModel.phaseValue == .EXTRAPOLATION {
                ResultView
            }
            
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
        .alert("Demo Mode", isPresented: $showDemoModeAlert) {
            Button("OK",role: .none) {
                showDemoModeAlert = false
            }
                
        } message: {
            Text("This is a demo extrapolation library, its results have no sense. To easily develop your own real AI libraries, use the free ST tool:\nNanoEdge AI Studio.")
        }
        .alert("WARNING!", isPresented: $askIfForceStartCommand) {
            Button("CANCEL", role: .cancel) {
                askIfForceStartCommand = false
            }
            
            Button("OK", role: .destructive) {
                messageAlert = "Start Extrapolation"
                showAlert = true
                writeStartCommand()
                
                askIfForceStartCommand = false
            }
        } message: {
            Text("Resources are busy with another process. Do you want to stop it and start NEAI-Extrapolation anyway?")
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
            delegateHandler = NEAIAExtrapolationNodeBlueDelegateHandler(viewModel: viewModel,node: node)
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
    
    
    private func writeStopCommand() {
        delegateHandler?.sendNEAICommand(NEAIExtrapolationCommand.stop)
    }
    
    private func writeStartCommand() {
        delegateHandler?.sendNEAICommand(NEAIExtrapolationCommand.start)
    }
    
}

class NEAIAExtrapolationNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: NEAIExtrapolationDemoViewModel
    let node: Node
    
    init(viewModel: NEAIExtrapolationDemoViewModel,node: Node) {
        self.viewModel = viewModel
        self.node = node
    }
    
    func sendNEAICommand(_ command: NEAIExtrapolationCommand) {
        if let neaiFeature = node.characteristics.first(with: NEAIExtrapolationFeature.self) {
            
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
        case let sample as FeatureSample<NEAIExtrapolationData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
