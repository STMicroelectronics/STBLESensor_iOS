//
//  LedControlDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 27/10/2026.
//

import SwiftUI
import STBlueSDK
import STUI



public struct LedControlDemoView: View {
    
    @StateObject private var viewModel: LedControlDemoViewModel
    @State private var delegateHandler: LedControlBlueDelegateHandler?
    @State private var isImageOn = false
    @State private var bellRingScale: CGFloat = 1.0
    
    @State private var rssiTimer: Timer?
    
    private var titleImage: String {
        isImageOn ? "switch_led_on" : "switch_led_off"
    }
    
    @State private var colorBellRing: Color = SUIColorLayout.infoBlue.color
    
    let node: Node
    
    init (node: Node) {
        self.node = node
        
        _viewModel = StateObject(wrappedValue: LedControlDemoViewModel(node: node))
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            HStack {
                Image("img_signal_bars", bundle: STUI.bundle)
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 64, height: 64)
                    .padding(.leading, 16)
                Text("RSSI: \(viewModel.rssi) [dBm]")
                
                Spacer()
                
            }.frame(maxWidth: .infinity)
            
            if viewModel.eventString == nil {
                
                HStack {
                    Image("stm32wb_bell_ring", bundle: STDemos.bundle)
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 64, height: 64)
                        //.scaleEffect(bellRingScale)
                        .foregroundColor(SUIColorLayout.stGray3.color)
                        .padding(.leading, 16)
                    Text("NO alarm received")
                    
                    Spacer()
                }.frame(maxWidth: .infinity)
                
                Text("Press SW1 button to identify the board")
                    .font(.title)
                    .bold()
                    .foregroundColor(SUIColorLayout.primary.color)
                    .multilineTextAlignment(.center)
                
                
                
            } else {
                
                HStack {
                    Image("stm32wb_bell_ring", bundle: STDemos.bundle)
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 64, height: 64)
                        .scaleEffect(bellRingScale)
                        .foregroundColor(colorBellRing)
                        .padding(.leading, 16)
                    Text(viewModel.eventString!)
                    Spacer()
                }.frame(maxWidth: .infinity)
                
                
                HStack (alignment: .center) {
                    Image(titleImage, bundle: STDemos.bundle)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity)
                        .onTapGesture {
                            viewModel.sendSwitchTypeCommand(  isImageOn ? .switchOffLed : .switchOnLed)
                            withAnimation(.easeInOut(duration: 0.4)) {
                                isImageOn = isImageOn ? false : true
                            }
                            
                        }
                }.frame(maxWidth: .infinity)
                
                
                Text("Click on image to change the Led Status")
                    .font(.title3)
                    .foregroundColor(SUIColorLayout.primary.color)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            
            Spacer()
            
        }
        .frame(maxWidth: .infinity,maxHeight: .infinity)
        .padding(16)
        .onAppear {
            delegateHandler = LedControlBlueDelegateHandler(viewModel: viewModel)
            if let delegateHandler = delegateHandler {
                BlueManager.shared.addDelegate(delegateHandler)
            }
            
            rssiTimer?.invalidate()
            rssiTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                BlueManager.shared.readRSSI(for: node)
            }
        }
        .onDisappear {
            rssiTimer?.invalidate()
            rssiTimer = nil
            
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
        }
        .onChange(of: viewModel.status) { _, status in
            withAnimation(.easeInOut(duration: 0.4)) {
                colorBellRing = (status != 0) ? SUIColorLayout.yellow.color : SUIColorLayout.infoBlue.color
            }
        }
        .onChange(of: viewModel.eventString) { oldValue, newValue in
            guard oldValue != newValue else { return }
            triggerBellRingZoomAnimation()
        }
    }
    
    private func triggerBellRingZoomAnimation() {
        withAnimation(.easeInOut(duration: 0.2)) {
            bellRingScale = 1.3
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeInOut(duration: 0.2)) {
                bellRingScale = 1.0
            }
        }
    }
}

class LedControlBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: LedControlDemoViewModel
    
    init(viewModel: LedControlDemoViewModel) {
        self.viewModel = viewModel
    }
    
    func manager(_ manager: BlueManager, discoveringStatus isDiscovering: Bool) {}
    func manager(_ manager: BlueManager, didDiscover node: Node) {}
    func manager(_ manager: BlueManager, didRemoveDiscovered nodes: [Node]) {}
    
    func manager(_ manager: BlueManager, didChangeStateFor node: Node) {
        guard let rssi = node.rssi else { return }
        viewModel.updateRSSI(with: rssi)
    }
    
    func manager(_ manager: BlueManager, didReceiveCommandResponseFor node: Node, feature: Feature, response: FeatureCommandResponse) {}
    func manger(_ service: BlueManager, receivedDebugConsoleDataFor node: Node, data: Data) {}
    func manager(_ manager: BlueManager, didUpdateValueFor node: Node, feature: Feature, sample: AnyFeatureSample?) {
        guard let sample = sample else { return }
        switch sample {
        case let sample as FeatureSample<STM32SwitchStatusData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
