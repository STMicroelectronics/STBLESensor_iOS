//
//  AccelerationEventDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 06/11/2026.
//


import SwiftUI
import STBlueSDK
import STUI
import STCore

public struct AccelerationEventDemoView: View {
    
    @StateObject private var viewModel = AccelerationEventDemoViewModel()
    @State private var delegateHandler: AccelerationEventNodeBlueDelegateHandler?
    
    @State private var selectedDemoMode: AccelerationEventCommand
    
    @State private var errorText: String? = nil
    
    @State private var scaleImage: CGFloat = 1
    
    let node: Node
    let supportedEventByBoardClass = AccEventSupportedTypesForBoardModel()
    let supportedEventTypes: [AccelerationEventCommand]?
    
    init (node: Node) {
        self.node = node
        self.supportedEventTypes = supportedEventByBoardClass.getSupportedEvents(type: node.type)
        self.selectedDemoMode = supportedEventByBoardClass.getDefaultEvent(type: node.type)
    }
    
    public var body: some View {
        
        let accEventWithTimeStamp = viewModel.accEventWithTimeStamp
        let steps = viewModel.steps
        
        //
        //        let activityType = viewModel.activityType
        //        let activityCounter =  viewModel.activityCounter
        
        if let supportedEventTypes = supportedEventTypes {
            VStack (alignment: .center) {
                HStack(alignment: .center, spacing: 8) {
                    Text("Event:")
                        .font(.title2)
                        .bold()
                        .foregroundColor(SUIColorLayout.primary.color)
                        .padding(.leading, 16)
                    
                    Menu {
                        ForEach(supportedEventTypes.indices, id: \.self) { index in
                            Button {
                                
                                //disable the current one
                                let commandToDisable = selectedDemoMode.getDisableCommand()
                                delegateHandler?.sendAccelerationEventTypeCommand(commandToDisable)
                                
                                selectedDemoMode = supportedEventTypes[index]
                                
                                //enable the new one
                                let commandToEnable = selectedDemoMode.getEnableCommand()
                                delegateHandler?.sendAccelerationEventTypeCommand(commandToEnable)
                                
                            } label: {
                                Text(supportedEventTypes[index].description)
                            }
                        }
                    } label: {
                        Label(selectedDemoMode.description, systemImage: "chevron.down")
                            .font(.title2)
                            .bold()
                            .foregroundColor(SUIColorLayout.primary.color)
                    }
                    
                    Spacer()
                }
                .padding(.vertical, 24)
                
                
                if selectedDemoMode.isMultiple {
                    
                    AccelerationEventMultiEventsView(accEventWithTimeStamp: accEventWithTimeStamp,
                                                     steps: steps,
                                                     supportedEventTypes: supportedEventTypes)
                    
                } else {
                    
                    //For giving more space for scale up animation
                    Spacer().frame(height: 16)
                    
                    
                    if let orientationImageString = accEventWithTimeStamp.event.getImage() {
                        // if it's one orientation event... put the right image
                        Image(orientationImageString, bundle: .module)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 240, height: 240)
                            .foregroundColor(SUIColorLayout.primary.color)
                            .scaleEffect(scaleImage)
                    } else  {
                        // otherwise put the default image
                        Image(selectedDemoMode.getImage(), bundle: .module)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 240, height: 240)
                            .foregroundColor(SUIColorLayout.primary.color)
                            .scaleEffect(scaleImage)
                        
                        
                    }
                    
                    //For giving more space for scale up animation
                    Spacer().frame(height: 32)
                    
                    if(selectedDemoMode.isPedometer){
                        Text("\(steps) TS: \(accEventWithTimeStamp.timestamp)")
                            .font(.body)
                            .foregroundColor(SUIColorLayout.primary.color)
                            .contentTransition(.numericText(value: Double(steps)))
                            .animation(.easeInOut(duration: 0.3), value: steps)
                    } else {
                        if accEventWithTimeStamp.timestamp != 0 {
                            Text("\(accEventWithTimeStamp.event.description) TS: \(accEventWithTimeStamp.timestamp)")
                                .font(.body)
                                .foregroundColor(SUIColorLayout.primary.color)
                        } else {
                            Text("\(accEventWithTimeStamp.event.description) TS: \(accEventWithTimeStamp.timestamp)")
                                .font(.body)
                                .foregroundColor(SUIColorLayout.primary.color)
                        }
                    }
                    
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
            .onChange(of: accEventWithTimeStamp) { _, accEventWithTimeStamp in
                triggerAnimationForSingleEvent()
            }
            .onChange(of: selectedDemoMode) { _, selectedDemoMode in
                viewModel.resetRecognizedEvent()
            }
            .onAppear {
                delegateHandler = AccelerationEventNodeBlueDelegateHandler(viewModel: viewModel, node: node)
                if let delegateHandler = delegateHandler {
                    BlueManager.shared.addDelegate(delegateHandler)
                }
                
                //Disable the Multiple Event
                delegateHandler?.sendAccelerationEventTypeCommand(.multiple(enabled: false))
                
                //Enable the default one
                delegateHandler?.sendAccelerationEventTypeCommand(selectedDemoMode.getEnableCommand())
                
            }
            .onDisappear {
                if let delegateHandler = delegateHandler {
                    BlueManager.shared.removeDelegate(delegateHandler)
                }
            }
        } else {
            VStack(alignment: .center) {
                Text("Acceleration Events are not defined for this board type!")
                    .font(.title)
                    .bold()
                    .foregroundColor(SUIColorLayout.red.color)
                    .multilineTextAlignment(.center)
                
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private func triggerAnimationForSingleEvent() {
        withAnimation(.linear(duration: 0.4)) {
            scaleImage = 1.3
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.linear(duration: 0.1)) {
                scaleImage = 1.0
            }
        }
    }
}

class AccelerationEventNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: AccelerationEventDemoViewModel
    var node: Node
    
    init(viewModel: AccelerationEventDemoViewModel,node: Node) {
        self.viewModel = viewModel
        self.node = node
    }
    
    func sendAccelerationEventTypeCommand(_ accEventCommand: AccelerationEventCommand) {
        
        if let accEventFeature = node.characteristics.first(with: AccelerationEventFeature.self) {
            
            if let accEventFeature = accEventFeature as? AccelerationEventFeature {
                accEventFeature.setPedometerStatus(accEventCommand.isPedometer)
            }
            
            BlueManager.shared.sendCommand(FeatureCommand(type: accEventCommand, data: accEventCommand.payload),
                                           to: node,
                                           feature: accEventFeature)
            
            Logger.debug(text: accEventCommand.description)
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
        case let sample as FeatureSample<AccelerationEventData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
