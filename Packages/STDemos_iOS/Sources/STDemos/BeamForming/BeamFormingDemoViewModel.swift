//
//  BeamFormingDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 17/11/2026.
//


import Foundation
import STBlueSDK
import DGCharts

class BeamFormingDemoViewModel: ObservableObject {
    
    @Published var codecLabel: String = ""
    @Published var samplingLabel: String = ""
    @Published var currentVolume: Float = 50.0
    
    var audioFeature: Feature?
    var controlFeature: Feature?
    var audioPlayer: AudioPlayer?
    
    let maxVolume:Float = 100
    private let maxNumOfSamples = 1000
    
    @Published var plotEntries: [AudioPlotEntry] = []
    
    var sampleNum = 0;
    
    func updateAudioPlot(data: Data) {
        
        let value = data.withUnsafeBytes { (ptr: UnsafeRawBufferPointer) -> Int16? in
            return ptr.bindMemory(to: Int16.self).first
        }
        
        if let value = value {
            plotEntries.append(AudioPlotEntry(x: Double(sampleNum), y: Double(value)))
            sampleNum+=1
            
            //keep the latest maxNumOfSamples
            if plotEntries.count > maxNumOfSamples {
                plotEntries.removeFirst()
            }
        }
    }
    
    func startAudioPlayer(controlFeature: Feature,  audioFeature: Feature) {
        self.controlFeature = controlFeature
        self.audioFeature = audioFeature
        
        guard let audioFeature = audioFeature as? AudioDataFeature else { return }
        self.audioPlayer = AudioPlayer(audioFeature.codecManager)
        
        setVolume()
        
        codecLabel = audioFeature.codecManager.codecName
        samplingLabel = "\(audioFeature.codecManager.samplingFequency) kHz"
        
    }
    
    func setVolume() {
        audioPlayer?.volume = currentVolume/maxVolume
    }
    
    func setMute(_ value: Bool) {
        audioPlayer?.mute = value
    }
}
