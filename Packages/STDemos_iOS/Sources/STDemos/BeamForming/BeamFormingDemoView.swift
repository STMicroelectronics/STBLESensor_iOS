//
//  BeamFormingDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 17/11/2026.
//


import SwiftUI
import STBlueSDK
import STUI



public struct BeamFormingDemoView: View {
    
    @StateObject private var viewModel = BeamFormingDemoViewModel()
    @State private var delegateHandler: BeamFormingNodeBlueDelegateHandler?
    
    @State private var isMute: Bool = false
    @State private var showBeamForming = false
    @State private var beamCheckStates: [BeamFormingCheck]
    
    let node: Node
    let apdcm: Bool
    
    init (node: Node, apdcm: Bool) {
        self.node = node
        self.apdcm = apdcm
        _beamCheckStates = State(initialValue: fillBeamFormingChecksArray(node.type))
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Codec: \(viewModel.codecLabel)")
                    .bold()
                Text("Sampling Rate: \(viewModel.samplingLabel)")
                    .bold()
                HStack (spacing: 8){
                    Text("Volume:")
                        .bold()
                    Image(systemName: isMute ? "speaker.slash" : "speaker.wave.2")
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                        .foregroundColor(SUIColorLayout.primary.color)
                        .onTapGesture {
                            isMute = !isMute
                            viewModel.setMute(isMute)
                        }
                    Slider(value: $viewModel.currentVolume, in: 0...viewModel.maxVolume, step: 5,
                           onEditingChanged: { editing in
                        if !editing {
                            viewModel.setVolume()
                        }
                    })
                }.frame(maxWidth: .infinity)
            }
            .padding(.top, 16)
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(Color.white)
            .cornerRadius(8)
            .padding(8)
            .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            
            ZStack(alignment: .center) {
                //Board Image
                ZStack {
                    Image(getBoardImageName(), bundle: STUI.bundle)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                }.frame(width: 240, height: 240)
                if(showBeamForming) {
                    // Draw 8 checkbox points equally spaced on a circle.
                    ForEach(beamCheckStates.indices, id: \.self) { index in
                        let angle = Angle.degrees(Double(index) * 45.0 - 90.0)
                        let radius: CGFloat = 115
                        if(beamCheckStates[index].isActive) {
                            Button {
                                if !beamCheckStates[index].isChecked {
                                    //Change the state ONLY if it was not already checked
                                    beamCheckStates[index].isChecked.toggle()
                                    //Change the other beam Checks
                                    for i in 0..<beamCheckStates.count {
                                        if i != index {
                                            beamCheckStates[i].isChecked = false
                                        }
                                    }
                                    changeBeamFormingDirection(beamCheckStates[index].direction)
                                }
                            } label: {
                                Image(systemName: beamCheckStates[index].isChecked ? "circle.fill" : "circle")
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 20, height: 20)
                                    .foregroundColor(beamCheckStates[index].isChecked ? SUIColorLayout.accent.color : SUIColorLayout.primary.color)
                            }
                            .buttonStyle(.plain)
                            .offset(
                                x: CGFloat(cos(angle.radians)) * radius,
                                y: CGFloat(sin(angle.radians)) * radius
                            )
                        } else {
                            
                            Text("").offset(
                                x: CGFloat(cos(angle.radians)) * radius,
                                y: CGFloat(sin(angle.radians)) * radius
                            )
                        }
                    }
                }
            }
            .padding(.vertical,8)
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(Color.white)
            .cornerRadius(8)
            .padding(8)
            .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            
            AudioChartView(dataPoints: viewModel.plotEntries, color: UIColor(SUIColorLayout.accent.color), label: "Audio")
                .frame(maxWidth: .infinity)
                .padding(8)
                .background(Color.white)
                .cornerRadius(8)
                .padding(8)
                .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
        .onAppear {
            delegateHandler = BeamFormingNodeBlueDelegateHandler(viewModel: viewModel,apdcm: apdcm)
            if let delegateHandler = delegateHandler {
                BlueManager.shared.addDelegate(delegateHandler)
            }
            
            //Setup the features based on the codec type (APDCM or OPUS)
            if apdcm {
                if let audioFeature = node.characteristics.allFeatures().first(where: {feature in feature is ADPCMAudioFeature}),
                   let controlFeature = node.characteristics.allFeatures().first(where: {feature in feature is ADPCMAudioSyncFeature}) {
                    viewModel.startAudioPlayer(controlFeature: controlFeature,  audioFeature: audioFeature)
                }
            } else {
                if let audioFeature = node.characteristics.allFeatures().first(where: {feature in feature is OpusAudioFeature}),
                   let controlFeature = node.characteristics.allFeatures().first(where: {feature in feature is OpusAudioConfFeature}) {
                    viewModel.startAudioPlayer(controlFeature: controlFeature,  audioFeature: audioFeature)
                }
            }
            
            //enable the beamForming
            Task {
                // Wait for 2 seconds
                try? await Task.sleep(for: .seconds(2))
                
                // Execute on the main actor
                await MainActor.run {
                    showBeamForming = true
                    enableBeamForming(true,direction: .right)
                }
            }
        }
        .onDisappear {
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
        }
    }
    
    func getBoardImageName() -> String {
        return node.type.schemaImageName
    }
    
    private  func enableBeamForming(_ value: Bool, direction: BeamFormingDirection) {
        if let  feature =  node.characteristics.allFeatures().first(where: {feature in feature is BeamFormingFeature})  {
            let command = BeamFormingCommand.enable(enabled: value)
            
            BlueManager.shared.sendCommand(FeatureCommand(type: command, data: command.payload),
                                           to: node,
                                           feature: feature)
            
            if value {
                let command2 = BeamFormingCommand.setDirection(direction: direction)
                
                BlueManager.shared.sendCommand(FeatureCommand(type: command2, data: command2.payload),
                                               to: node,
                                               feature: feature)
                
                let command3 = BeamFormingCommand.setBeamType(beamType: .strong)
                
                BlueManager.shared.sendCommand(FeatureCommand(type: command3, data: command3.payload),
                                               to: node,
                                               feature: feature)
            }
        }
    }
    
    private func changeBeamFormingDirection(_ direction: BeamFormingDirection) {
        if let  feature =  node.characteristics.allFeatures().first(where: {feature in feature is BeamFormingFeature})  {
            let command = BeamFormingCommand.setDirection(direction: direction)
            
            BlueManager.shared.sendCommand(FeatureCommand(type: command, data: command.payload),
                                           to: node,
                                           feature: feature)
        }
    }
}

class BeamFormingNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: BeamFormingDemoViewModel
    var apdcm: Bool
    
    init(viewModel: BeamFormingDemoViewModel,apdcm: Bool) {
        self.viewModel = viewModel
        self.apdcm = apdcm
    }
    
    func manager(_ manager: BlueManager, discoveringStatus isDiscovering: Bool) {}
    func manager(_ manager: BlueManager, didDiscover node: Node) {}
    func manager(_ manager: BlueManager, didRemoveDiscovered nodes: [Node]) {}
    
    func manager(_ manager: BlueManager, didChangeStateFor node: Node) {}
    
    func manager(_ manager: BlueManager, didReceiveCommandResponseFor node: Node, feature: Feature, response: FeatureCommandResponse) {}
    func manger(_ service: BlueManager, receivedDebugConsoleDataFor node: Node, data: Data) {}
    func manager(_ manager: BlueManager, didUpdateValueFor node: Node, feature: Feature, sample: AnyFeatureSample?) {
        
        if let audioFeature = feature as? AudioDataFeature,
           let sample = sample as? FeatureSample<ADPCMAudioData>,
           let data = sample.data?.audio,
           let audioPlayer = viewModel.audioPlayer,
           feature.type.uuid == audioFeature.type.uuid {
            if !data.isEmpty {
                audioPlayer.playSample(sample: data)
                
                viewModel.updateAudioPlot(data: data)
            }
        } else {
            if let audioFeature = viewModel.audioFeature as? AudioDataFeature,
               let controlFeature = viewModel.controlFeature,
               let sample = sample,
               feature.type.uuid == controlFeature.type.uuid {
                audioFeature.codecManager.updateParameters(from: sample)
            }
        }
    }
}
