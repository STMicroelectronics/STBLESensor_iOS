//
//  ExtendedConfigurationDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 19/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI

public struct ExtendedConfigurationDemoView: View {
    
    @StateObject private var viewModel: ExtendedConfigurationDemoViewModel
    @State private var delegateHandler: ExtendedConfigurationNodeBlueDelegateHandler?
    
    let node: Node
    
    init (node: Node) {
        self.node = node
        _viewModel = StateObject(
            wrappedValue: ExtendedConfigurationDemoViewModel(node: node)
        )
    }
    
    
    public var body: some View {
        ZStack {
            ScrollView(.vertical) {
                VStack(spacing: 16) {
                    Spacer().frame(height:16)
                    //Board Report
                    
                    if viewModel.model.isEmpty {
                        Text("...Waiting Avaible Commands....")
                            .font(.title)
                            .foregroundColor(SUIColorLayout.yellowWarning.color)
                            .padding(16)
                            .frame(maxWidth: .infinity,maxHeight: .infinity, alignment: .center)
                    } else {
                        
                        if let bankStatus = viewModel.bankStatus {
                            BanksStatusView(bankStatus: bankStatus,node: node,
                                            onSwapBanks:  {
                                viewModel.swapBanks()
                            },
                                            onCancel: {
                                viewModel.bankStatus = nil
                            },
                                            onInstall: { selectedFirmware in
                                
                                viewModel.openFirmwareUpgrade(firmware: selectedFirmware)
                            }
                            )
                        } else {
                            
                            if viewModel.model.contains(.boardReport) {
                                ExtendedConfigurationCard(title: "Board Report", iconName: "ic_ext_conf_report",expanded: viewModel.availableCommands.boardReportNotEmpty) {
                                    Text("STM32 UID")
                                        .foregroundColor(viewModel.availableCommands.contains(.UID) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.UID)
                                        }
                                    
                                    Text("Version Firmware")
                                        .foregroundColor(viewModel.availableCommands.contains(.versionFw) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.versionFw)
                                        }
                                    
                                    Text("Info")
                                        .foregroundColor(viewModel.availableCommands.contains(.info) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.info)
                                        }
                                    
                                    Text("Help")
                                        .foregroundColor(viewModel.availableCommands.contains(.help) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.help)
                                        }
                                    
                                    Text("Power Status")
                                        .foregroundColor(viewModel.availableCommands.contains(.powerStatus) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.powerStatus)
                                        }
                                }
                            }
                            
                            if viewModel.model.contains(.boardSecurity) {
                                ExtendedConfigurationCard(title: "Board Security", iconName: "ic_ext_conf_security",expanded: viewModel.availableCommands.boardSecurityNotEmpty) {
                                    Text("Change Security PIN")
                                        .foregroundColor(viewModel.availableCommands.contains(.changePIN) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.changePIN)
                                        }
                                    
                                    Text("Clear Security Database")
                                        .foregroundColor(viewModel.availableCommands.contains(.clearDB) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.clearDB)
                                        }
                                }
                            }
                            
                            if viewModel.model.contains(.boardControl) {
                                ExtendedConfigurationCard(title: "Board Control", iconName: "ic_ext_conf_control", expanded: viewModel.availableCommands.boardControlNotEmpty) {
                                    Text("Reboot on DFU Mode")
                                        .foregroundColor(viewModel.availableCommands.contains(.DFU) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.DFU)
                                        }
                                    
                                    Text("Poweroff")
                                        .foregroundColor(viewModel.availableCommands.contains(.off) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.off)
                                        }
                                    
                                    Text("Firmware Download")
                                        .foregroundColor(viewModel.availableCommands.contains(.readBankStatus) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.readBankStatus)
                                        }
                                    
                                    Text("Firmware Swap")
                                        .foregroundColor(viewModel.availableCommands.contains(.bankSwap) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.bankSwap)
                                        }
                                }
                            }
                            
                            if viewModel.model.contains(.boardSettings) {
                                ExtendedConfigurationCard( title: "Board Settings", iconName: "ic_ext_conf_settings", expanded: viewModel.availableCommands.boardSettingsNotEmpty) {
                                    Text("Set Name")
                                        .foregroundColor(viewModel.availableCommands.contains(.setName) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.setName)
                                        }
                                    
                                    Text("Read Custom Commands")
                                        .foregroundColor(viewModel.availableCommands.contains(.readCustomCommand) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.readCustomCommand)
                                        }
                                    
                                    Text("Set Time")
                                        .foregroundColor(viewModel.availableCommands.contains(.setTime) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.setTime)
                                        }
                                    
                                    Text("Set Date")
                                        .foregroundColor(viewModel.availableCommands.contains(.setDate) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.setDate)
                                        }
                                    
                                    Text("Set Wi-Fi credentials")
                                        .foregroundColor(viewModel.availableCommands.contains(.setWiFi) ? SUIColorLayout.primary.color : SUIColorLayout.stGray3.color)
                                        .onTapGesture {
                                            viewModel.sendCommand(.setWiFi)
                                        }
                                }
                            }
                            
                            if viewModel.model.contains(.customCommands) {
                                ExtendedConfigurationCard(title: "Custom Commands", iconName: "ic_ext_conf_custom_commands") {
                                    ForEach(viewModel.customCommands.indices, id: \.self) { index in
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(viewModel.customCommands[index].name)
                                            if let note = viewModel.customCommands[index].note {
                                                Text(note)
                                                    .font(.caption)
                                                    .foregroundColor(SUIColorLayout.stGray3.color)
                                                    .multilineTextAlignment(.leading)
                                            }
                                        }
                                        .onTapGesture {
                                            viewModel.sendCustomCommand(viewModel.customCommands[index])
                                        }
                                    }
                                }
                            }
                        }
                        
                        Spacer()
                    }
                }
                .frame(maxWidth: .infinity,maxHeight: .infinity)
                .padding(.horizontal, 8)
            }
            
            if viewModel.showSetNewNameDialog {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        viewModel.showSetNewNameDialog = false
                    }
                
                SetNewNameDialogView(initialName: node.name ?? "", onConfirm: { name in
                    viewModel.setNameCommand(name)
                    viewModel.showSetNewNameDialog = false
                }, onCancel: {
                    viewModel.showSetNewNameDialog = false
                })
                .padding(16)
                .frame(maxWidth: 360)
                .background(SUIColorLayout.background.color)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(SUIColorLayout.primary.color.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal, 24)
            }
            
            if viewModel.showSetNewPINDialog {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        viewModel.showSetNewPINDialog = false
                    }
                
                SetNewPINDialogView(onConfirm: { newPin in
                    viewModel.setChangePinCommand(newPin)
                    viewModel.showSetNewPINDialog = false
                }, onCancel: {
                    viewModel.showSetNewPINDialog = false
                })
                .padding(16)
                .frame(maxWidth: 360)
                .background(SUIColorLayout.background.color)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(SUIColorLayout.primary.color.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal, 24)
            }
            
            if viewModel.showSwapBankDialog {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        viewModel.showSwapBankDialog = false
                    }
                
                SwapBanksDialogView(onConfirm: {
                    viewModel.swapBanks()
                    viewModel.showSwapBankDialog = false
                }, onCancel: {
                    viewModel.showSwapBankDialog = false
                })
                .padding(16)
                .frame(maxWidth: 360)
                .background(SUIColorLayout.background.color)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(SUIColorLayout.primary.color.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal, 24)
            }
            
            if viewModel.showWiFiDialog {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        viewModel.showWiFiDialog = false
                    }
                
                WiFiDialogView(onConfirm: { wifiSettings in
                    viewModel.setWifiCommand(wiFiSettings: wifiSettings)
                    viewModel.showWiFiDialog = false
                }, onCancel: {
                    viewModel.showWiFiDialog = false
                })
                .padding(16)
                .frame(maxWidth: 360)
                .background(SUIColorLayout.background.color)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(SUIColorLayout.primary.color.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal, 24)
            }
            
            
            if let customCommand = viewModel.customCommandForDialog {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture {
                        viewModel.customCommandForDialog = nil
                    }
                
                CustomCommandDialogView(
                    customCommand: customCommand,
                    onConfirmString: { string in
                        viewModel.sendCustomCommand(customCommand,string: string)
                        viewModel.customCommandForDialog = nil
                    },
                    onConfirmInteger: { int in
                        viewModel.sendCustomCommand(customCommand,int: int)
                        viewModel.customCommandForDialog = nil
                    },
                    
                    onCancel: {
                        viewModel.customCommandForDialog = nil
                    })
                .padding(16)
                .frame(maxWidth: 360)
                .background(SUIColorLayout.background.color)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(SUIColorLayout.primary.color.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal, 24)
            }
            
        }
        .alert(viewModel.dialogContent.title, isPresented: $viewModel.showDialogContent) {
            
        } message: {
            Text(viewModel.dialogContent.message)
                .font(.footnote)
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.showSetNewNameDialog)
        .overlay(alignment: .bottom) {
            if viewModel.showAlert {
                Text(viewModel.messageAlert)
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
        .animation(.easeInOut(duration: 0.25), value: viewModel.showAlert)
        .onChange(of: viewModel.showAlert) { _, newValue in
            if viewModel.showAlert {
                Task {
                    // Wait for 3 seconds
                    try? await Task.sleep(for: .seconds(3))
                    
                    // Execute on the main actor
                    await MainActor.run {
                        viewModel.showAlert = false
                    }
                }
            }
        }
        .onAppear {
            delegateHandler = ExtendedConfigurationNodeBlueDelegateHandler(viewModel: viewModel, node: node)
            if let delegateHandler = delegateHandler {
                BlueManager.shared.addDelegate(delegateHandler)
            }
            //Read the supported Commands
            viewModel.readSupportedCommands()
        }
        .onDisappear {
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
        }
        .navigationDestination(item: $viewModel.selectedDestination) { destination in
            
            switch destination {
            case .firmwareUpgrade(let firmware):
                SUIFirmwareSelectView(configuration: firmware, onFinished: {
                    viewModel.dialogContent = DialogContent(title: "Firmware Upgrade", message: "Firmware upgrade process completed successfully.")
                    viewModel.showDialogContent = true
                })
            }
        }
    }
}

class ExtendedConfigurationNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: ExtendedConfigurationDemoViewModel
    var node: Node
    
    init(viewModel: ExtendedConfigurationDemoViewModel,node: Node) {
        self.viewModel = viewModel
        self.node = node
    }
    
    func manager(_ manager: BlueManager, discoveringStatus isDiscovering: Bool) {}
    func manager(_ manager: BlueManager, didDiscover node: Node) {}
    func manager(_ manager: BlueManager, didRemoveDiscovered nodes: [Node]) {}
    
    func manager(_ manager: BlueManager, didChangeStateFor node: Node) {}
    
    func manager(_ manager: BlueManager, didReceiveCommandResponseFor node: Node, feature: Feature, response: FeatureCommandResponse) {}
    func manger(_ service: BlueManager, receivedDebugConsoleDataFor node: Node, data: Data) {}
    func manager(_ manager: BlueManager, didUpdateValueFor node: Node, feature: Feature, sample: AnyFeatureSample?) {
        
        guard let sample = sample as? FeatureSample<ExtendedConfigurationData>,
              let response = sample.data?.response.value else { return }
        
        viewModel.manageResponse(response: response)
    }
}
