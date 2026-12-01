//
//  FFTDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 28/10/2026.
//


import SwiftUI
import STBlueSDK
import STUI

let LINE_CONFIG = [
    LineConfig(name:"X",color:ColorLayout.red.light),
    LineConfig(name:"Y",color:ColorLayout.green.light),
    LineConfig(name:"Z",color:ColorLayout.blue.light),
]

public struct FFTDemoView: View {
    
    @StateObject private var viewModel = FFTDemoViewModel()
    @State private var delegateHandler: FFTDemoBlueDelegateHandler?
    
    @State private var isPresentingDetailsView = false
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    public var body: some View {
        VStack (alignment: .center, spacing: 8) {
            
            ZStack(alignment: .center) {
                
                VStack (alignment: .center, spacing: 8) {
                    
//                    Text("[Y]")
//                        .frame(maxWidth: .infinity,alignment: .leading)
//                        .padding(.leading, 16)
//                    
                    FFTPlotView(dataSets: viewModel.dataSets,showLegend: !isPresentingDetailsView)
                    
                    Text("[X] Hz")
                        .frame(maxWidth: .infinity,alignment: .trailing)
                    
                }
                
                if (viewModel.maxPoint == nil && viewModel.timeDomainStats == nil) {
                    //Waiting the data
                    Text("Data Acquisition\non going").font(.title2)
                        .multilineTextAlignment(.center)
                        .foregroundColor(SUIColorLayout.primary.color)
                    
                }
                
            }
            .padding(8)
            .background(Color.white)
            .cornerRadius(8)
            .padding(8)
            .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            .overlay(alignment: .topTrailing) {
                if isPresentingDetailsView {
                    FFTDetailsView(maxPoint: viewModel.maxPoint, timeDomainStats: viewModel.timeDomainStats)
                        .padding([.top, .trailing], 8)
                }
            }
            
            HStack {
                VStack (alignment:.leading) {
                    Text("Loading Progress:").font(.caption)
                    ProgressView(value: viewModel.progress)
                }.padding([.leading, .trailing],8)
                
                Button("Details", action:{ isPresentingDetailsView = !isPresentingDetailsView }).buttonStyle(.borderedProminent)
                    .disabled( viewModel.maxPoint == nil && viewModel.timeDomainStats == nil)
            }.frame(maxWidth: .infinity).padding(.trailing,8)
        }
        .onAppear {
            delegateHandler = FFTDemoBlueDelegateHandler(viewModel: viewModel)
            if let delegateHandler = delegateHandler {
                BlueManager.shared.addDelegate(delegateHandler)
            }
            
            //Enable the Motor Time Parameters Feature notifications if available
            if let feature = node.characteristics.allFeatures().first(where: { $0 is MotorTimeParametersFeature }) {
                BlueManager.shared.enableNotifications(for: node, feature: feature)
            }
        }
        .onDisappear {
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
            //Disable the Motor Time Parameters Feature notifications if available
            if let feature = node.characteristics.allFeatures().first(where: { $0 is MotorTimeParametersFeature }) {
                BlueManager.shared.disableNotifications(for: node, feature: feature)
            }
            
            viewModel.resetFFT()
        }
    }
}

class FFTDemoBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: FFTDemoViewModel
    
    init(viewModel: FFTDemoViewModel) {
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
        case let sample as FeatureSample<FFTAmplitudeData>:
            viewModel.evaluateFFT(sample)
        case let sample as FeatureSample<MotorTimeParametersData>:
            viewModel.evaluateMotorParameters(sample)
        default:
            break
        }
    }
}
