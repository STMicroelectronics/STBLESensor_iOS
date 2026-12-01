//
//  HeartRateDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 09/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI

public struct HeartRateDemoView: View {
    
    private static let HUMAN_WIDTH:      CGFloat = 75
    private static let IMAGE_SIZE:       CGFloat = 50
    private static let VALUE_FRAME_SIZE: CGFloat = 90
    private static let CHART_SIZE:       CGFloat = 150
    
    @StateObject private var viewModel = HeartRateDemoViewModel()
    @State private var delegateHandler: HeartRateNodeBlueDelegateHandler?
    
    @State private var scaleHeartRate: CGFloat = 1.0
    @State private var scaleEnergy: CGFloat = 1.0
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    public var body: some View {
        
        VStack(spacing: 24) {
            
            Spacer().frame(height: 16)
            
            HStack(spacing: 24) {
                HumanBodyView(location: viewModel.bodySensorLocation)
                    .frame(width: Self.HUMAN_WIDTH, height: Self.HUMAN_WIDTH * HumanBodyView.SIZE_RATIO)
                
                
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Skin Contact")
                        skinContactView
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Sensor Position")
                        Text(viewModel.bodySensorLocation.description).bold()
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("RR Interval")
                        Text(String(format: "%1.2f s", viewModel.rrInterval))
                    }
                }
                
                Spacer()
                
            }
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(Color.white)
            .cornerRadius(8)
            .padding(8)
            .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            
            HStack{
                VStack {
                    Image("heartrate-red-icon", bundle: STDemos.bundle)
                        //.renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        //.foregroundColor(SUIColorLayout.red.color)
                        .scaleEffect(scaleHeartRate)
                        .frame(width: Self.IMAGE_SIZE, height: Self.IMAGE_SIZE)
                    Text("\(viewModel.rate)").bold().lineLimit(1)
                    Text("Bpm").bold().lineLimit(1)
                }
                .frame(width: Self.VALUE_FRAME_SIZE)
                .padding(.leading, 4)
                
                TamplateChartView(dataPoints: viewModel.chartPointsHeartRate, color: UIColor(SUIColorLayout.red.color), label: "Bpm")
                    .frame(height: Self.CHART_SIZE)
                
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(Color.white)
            .cornerRadius(8)
            .padding(8)
            .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            
            HStack{
                VStack {
                    Image("energy-icon", bundle: STDemos.bundle)
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .scaleEffect(scaleEnergy)
                        .foregroundColor(SUIColorLayout.yellow.color)
                        .frame(width: Self.IMAGE_SIZE, height: Self.IMAGE_SIZE)
                    Text("\(viewModel.energy)").bold().lineLimit(1)
                    Text("kcal").bold().lineLimit(1)
                }
                .frame(width: Self.VALUE_FRAME_SIZE)
                .padding(.leading, 4)
                
                TamplateChartView(dataPoints: viewModel.chartPointsEnergy, color: UIColor(SUIColorLayout.yellow.color), label: "kcal")
                    .frame(height: Self.CHART_SIZE)
                
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(Color.white)
            .cornerRadius(8)
            .padding(8)
            .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            
            Spacer()
            
        }
        .frame(maxWidth: .infinity,maxHeight: .infinity)
        .padding(.horizontal, 16)
        .onChange(of: viewModel.rate) { _, rate in
            if rate > 0 {
                triggerAnimationForHeartRate()
            }
        }
        .onChange(of: viewModel.energy) { _, energy in
            if energy  > 0 {
                triggerAnimationForEnergy()
            }
        }
        .onAppear {
            delegateHandler = HeartRateNodeBlueDelegateHandler(viewModel: viewModel)
            if let delegateHandler = delegateHandler {
                BlueManager.shared.addDelegate(delegateHandler)
            }
            
            //Search if there is the Body Sensor Location feature
            if let  feature =  node.characteristics.allFeatures().first(where: {feature in feature is BodySensorLocationFeature})  {
                
                //Enable the notification
                BlueManager.shared.enableNotifications(for: node, feature: feature)
                //Read the feature to get the initial value
                BlueManager.shared.read(feature: feature, for: node)
            }
            
        }
        .onDisappear {
            //Disable the notification for the Body Sensor Location feature if present
            if let  feature =  node.characteristics.allFeatures().first(where: {feature in feature is BodySensorLocationFeature})  {
                BlueManager.shared.disableNotifications(for: node, feature: feature)
            }
            
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
        }
    }
    
    private var skinContactView: some View {
        var icon: (name: String, color: Color, label: String)
        if !viewModel.skinContactSupported {
            icon = ("nosign", SUIColorLayout.red.color, "No Support")
        } else if viewModel.skinContactDetected {
            icon = ("checkmark", SUIColorLayout.green.color, "Yes")
        } else {
            icon = ("multiply", SUIColorLayout.red.color, "No")
        }
        
        return HStack {
            Image(systemName: icon.name)
                .foregroundColor(icon.color)
            Text(icon.label).bold()
        }
    }
    
    private func triggerAnimationForHeartRate() {
        withAnimation(.linear(duration: 0.4)) {
            scaleHeartRate = 1.2
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.linear(duration: 0.1)) {
                scaleHeartRate = 1.0
            }
        }
    }
    
    private func triggerAnimationForEnergy() {
        withAnimation(.linear(duration: 0.4)) {
            scaleEnergy = 1.2
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.linear(duration: 0.1)) {
                scaleEnergy = 1.0
            }
        }
    }
}

class HeartRateNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: HeartRateDemoViewModel
    
    init(viewModel: HeartRateDemoViewModel) {
        self.viewModel = viewModel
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
        case let sample as FeatureSample<HeartRateData>:
            viewModel.evaluateSample(sample)
        case let sample as FeatureSample<BodySensorLocationData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
