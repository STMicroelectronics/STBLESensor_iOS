//
//  BlueVoiceDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 16/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI

public struct BlueVoiceDemoView: View {
    
    @StateObject private var viewModel = BlueVoiceDemoViewModel()
    @State private var delegateHandler: BlueVoiceNodeBlueDelegateHandler?
    
    @State private var isMute: Bool = false
    @State private var showBeamForming = false
    @State private var beamFormingEnabled = false
    
    let node: Node
    let apdcm: Bool
    
    init (node: Node, apdcm: Bool) {
        self.node = node
        self.apdcm = apdcm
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
                
                if showBeamForming {
                    HStack(alignment: .center, spacing: 8) {
                        Text("BeamForming")
                            .bold()
                        Toggle(isOn: $beamFormingEnabled) {}
                            .tint(SUIColorLayout.primary.color)
                            .labelsHidden()
                    }
                }
            }
            .padding(.top, 16)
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
        .onChange(of: beamFormingEnabled) { _,status in
            enableBeamForming(status)
        }
        .onAppear {
            delegateHandler = BlueVoiceNodeBlueDelegateHandler(viewModel: viewModel,apdcm: apdcm)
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
            
            //Search if there is beamForming Feature:
            if let  feature =  node.characteristics.allFeatures().first(where: {feature in feature is BeamFormingFeature})  {
                showBeamForming = true
                BlueManager.shared.enableNotifications(for: node, feature: feature)
                //enable the beamForming
                Task {
                    // Wait for 2 seconds
                    try? await Task.sleep(for: .seconds(2))
                    
                    // Execute on the main actor
                    await MainActor.run {
                        enableBeamForming(true)
                        beamFormingEnabled = true
                    }
                }
            } else {
                showBeamForming = false
            }
            
        }
        .onDisappear {
            
            if showBeamForming {
                if let  feature =  node.characteristics.allFeatures().first(where: {feature in feature is BeamFormingFeature})  {
                    BlueManager.shared.disableNotifications(for: node, feature: feature)
                }
                showBeamForming = false
            }
            
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
        }
    }
    
    private  func enableBeamForming(_ value: Bool) {
        if let  feature =  node.characteristics.allFeatures().first(where: {feature in feature is BeamFormingFeature})  {
            let command = BeamFormingCommand.enable(enabled: value)
            
            BlueManager.shared.sendCommand(FeatureCommand(type: command, data: command.payload),
                                           to: node,
                                           feature: feature)
            
            if value {
                let command2 = BeamFormingCommand.setDirection(direction: .right)
                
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
}

class BlueVoiceNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: BlueVoiceDemoViewModel
    var apdcm: Bool
    
    init(viewModel: BlueVoiceDemoViewModel,apdcm: Bool) {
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
