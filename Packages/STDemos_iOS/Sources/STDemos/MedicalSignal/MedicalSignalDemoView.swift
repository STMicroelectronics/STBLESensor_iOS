//
//  MedicalSignalDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 10/11/2026.
//


import SwiftUI
import STBlueSDK
import STUI
import STCore

public struct MedicalSignalDemoView: View {
    
    @StateObject private var viewModel = MedicalSignalDemoViewModel()
    @State private var delegateHandler: MedicalSignalNodeBlueDelegateHandler?
    @State private var isDelegateRegistered: Bool = false
    
    @State private var hasMedicalSignal16: Bool = false
    @State private var isNotifyingMedicalSignal16: Bool = false
    
    @State private var hasMedicalSignal24: Bool = false
    @State private var isNotifyingMedicalSignal24: Bool = false
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    public var body: some View {
        VStack(spacing: 8) {
            //Button Row
            HStack {
                if self.hasMedicalSignal16 {
                    Button("Med16", systemImage:  self.isNotifyingMedicalSignal16 ? "stop.fill" : "play.fill", action:{
                        self.isNotifyingMedicalSignal16 = !self.isNotifyingMedicalSignal16
                        if self.isNotifyingMedicalSignal16 {
                            viewModel.resetData16Bit()
                        }
                        delegateHandler?.enableDisableNotificationForMedicalSignal16BitFeature(enable: self.isNotifyingMedicalSignal16)
                    })
                    .padding(8)
                    .foregroundColor(SUIColorLayout.systemWhite.color)
                    .background(SUIColorLayout.primary.color)
                    .buttonStyle(.borderedProminent)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    
                }
                
                if(self.hasMedicalSignal16 || self.hasMedicalSignal24) {
                    Spacer()
                    
                    Button("Reset", action:{
                        viewModel.resetData()
                    })
                    .padding(8)
                    .foregroundColor(SUIColorLayout.systemWhite.color)
                    .background(SUIColorLayout.primary.color)
                    .buttonStyle(.borderedProminent)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                
                Spacer()
                
                if self.hasMedicalSignal24 {
                    Button("Med24", systemImage:  self.isNotifyingMedicalSignal24 ? "stop.fill" : "play.fill", action:{
                        self.isNotifyingMedicalSignal24 = !self.isNotifyingMedicalSignal24
                        if self.isNotifyingMedicalSignal24 {
                            viewModel.resetData24Bit()
                        }
                        delegateHandler?.enableDisableNotificationForMedicalSignal24BitFeature(enable: isNotifyingMedicalSignal24)
                    })
                    .padding(8)
                    .foregroundColor(SUIColorLayout.systemWhite.color)
                    .background(SUIColorLayout.primary.color)
                    .buttonStyle(.borderedProminent)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    
                }
            }
            .padding([.top, .horizontal], 8)
            .frame(maxWidth: .infinity)
            
            //Medical Signal 16 Bit
            if(self.hasMedicalSignal16) {
                VStack(spacing: 4) {
                    Text(viewModel.yAxisTitleLabel16Bit)
                        .font(.footnote)
                        .frame(maxWidth: .infinity,alignment: .trailing)
                    
                    if let sigType = viewModel.sigType16Bit {
                        MedicalSignalPlotView(dataSets: viewModel.dataSets16Bit,sigType: sigType)
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(8)
                .background(Color.white)
                .cornerRadius(8)
                .padding(8)
                .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            }
            
            //Medical Signal 24 Bit
            if(self.hasMedicalSignal24) {
                VStack(spacing: 4) {
                    Text(viewModel.yAxisTitleLabel24Bit)
                        .font(.footnote)
                        .frame(maxWidth: .infinity,alignment: .trailing)
                    
                    if let sigType = viewModel.sigType24Bit {
                        MedicalSignalPlotView(dataSets: viewModel.dataSets24Bit,sigType: sigType)
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(8)
                .background(Color.white)
                .cornerRadius(8)
                .padding(8)
                .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            }
            
            //Raw Controlled data
            if(!viewModel.rawPnpPLControlledSample.isEmpty) {
                Text(viewModel.rawPnpPLControlledSample)
                    .font(.footnote)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
                    .background(Color.white)
                    .cornerRadius(8)
                    .padding(8)
                    .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            }
            
            if let errorText = viewModel.errorText {
                Text(errorText)
                    .font(.title3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .bold()
                    .foregroundColor(SUIColorLayout.red.color)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16)
        .onAppear {
            if delegateHandler == nil {
                delegateHandler = MedicalSignalNodeBlueDelegateHandler(viewModel: viewModel, node: node)
            }
            registerDelegateIfNeeded()
            
            //Check if there is the MedicalSignal16BitFeature
            if node.characteristics.allFeatures().first(where: {feature in feature is MedicalSignal16BitFeature}) != nil  {
                self.hasMedicalSignal16 = true
                self.isNotifyingMedicalSignal16 = true
            }
            
            //Check if there is the MedicalSignal24BitFeature
            if node.characteristics.allFeatures().first(where: {feature in feature is MedicalSignal24BitFeature}) != nil  {
                self.hasMedicalSignal24 = true
                self.isNotifyingMedicalSignal24 = true
            }
            
            //check if there is the PnPL Feature
            if let  feature =  node.characteristics.allFeatures().first(where: {feature in feature is PnPLFeature})  {
                
                viewModel.featuresPnpL = feature
                
                //Retrieve the Firmware Model from Firmware DB
                if let catalogService: CatalogService = Resolver.shared.resolve(),
                   let catalog = catalogService.catalog {
                    viewModel.firmwareDB = catalog.v2Firmware(with: node)
                }
                
                //Enable the notification
                BlueManager.shared.enableNotifications(for: node, feature: feature)
                
                //ask a Get Status all
                delegateHandler?.requestPnpLStatusUpdate()
            }
            
            
            //Check if there is the RawPnPLControlled Featrure
            if let  feature =  node.characteristics.allFeatures().first(where: {feature in feature is RawPnPLControlledFeature})  {
                viewModel.featuresRawControlled = feature
                //Enable the notification
                BlueManager.shared.enableNotifications(for: node, feature: feature)
            }
            
        }
        .onDisappear {
            
            //Disable the notification for PnPL Feature
            if let feature = viewModel.featuresPnpL {
                BlueManager.shared.disableNotifications(for: node, feature: feature)
            }
            
            //Disable the notification for RawPnPLControlled Feature
            if let feature = viewModel.featuresRawControlled {
                BlueManager.shared.disableNotifications(for: node, feature: feature)
            }
            
            unregisterDelegateIfNeeded()
        }
    }
    
    private func registerDelegateIfNeeded() {
        guard !isDelegateRegistered, let delegateHandler else { return }
        BlueManager.shared.addDelegate(delegateHandler)
        isDelegateRegistered = true
    }
    
    private func unregisterDelegateIfNeeded() {
        guard isDelegateRegistered, let delegateHandler else { return }
        BlueManager.shared.removeDelegate(delegateHandler)
        isDelegateRegistered = false
    }
}

final class MedicalSignalNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: MedicalSignalDemoViewModel
    
    private var node: Node
    
    init(viewModel: MedicalSignalDemoViewModel, node: Node) {
        self.viewModel = viewModel
        self.node = node
    }
    
    func requestPnpLStatusUpdate() {
        BlueManager.shared.sendPnpLCommand(PnpLCommand.status,  maxWriteLength: node.maxPnplMtu, to: node)
    }
    
    func enableDisableNotificationForMedicalSignal16BitFeature(enable: Bool) {
        if let  feature =  node.characteristics.allFeatures().first(where: {feature in feature is MedicalSignal16BitFeature})  {
            if enable {
                BlueManager.shared.enableNotifications(for: node, feature: feature)
            } else {
                BlueManager.shared.disableNotifications(for: node, feature: feature)
            }
        }
    }
    
    func enableDisableNotificationForMedicalSignal24BitFeature(enable: Bool) {
        if let  feature =  node.characteristics.allFeatures().first(where: {feature in feature is MedicalSignal24BitFeature})  {
            if enable {
                BlueManager.shared.enableNotifications(for: node, feature: feature)
            } else {
                BlueManager.shared.disableNotifications(for: node, feature: feature)
            }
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
        case let sample as FeatureSample<MedicalInfo>:
            viewModel.evaluateSample(sample)
        case let sample as FeatureSample<RawPnPLControlledData>:
            viewModel.evaluateSample(sample)
        case let sample as FeatureSample<PnPLData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
