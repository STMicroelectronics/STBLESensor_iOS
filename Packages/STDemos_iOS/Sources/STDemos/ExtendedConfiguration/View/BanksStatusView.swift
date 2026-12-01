//
//  BanksStatusView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 22/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI
import STCore

public struct BanksStatusView: View {
    let bankStatus: BankStatusResponse
    let node: Node
    private let onSwapBanks: () -> Void
    private let onCancel: () -> Void
    private let onInstall: (Firmware) -> Void
    
    @State private var bank1Active: Bool
    @State private var bank1FwName: String
    @State private var bank1Firmware: Firmware?
    @State private var toggle1Active: Bool = true
    
    @State private var bank2Active: Bool
    @State private var bank2FwName: String
    @State private var bank2Firmware: Firmware?
    @State private var toggle2Active: Bool = true
    
    @State private var showSwapBanksDialog: Bool = false
    @State private var selectedFirmware: Firmware? = nil
    
    @State private var openFwSelection: Bool = false
    @State private var currentFw: Firmware?
    
    init(bankStatus: BankStatusResponse, node: Node, onSwapBanks: @escaping () -> Void, onCancel: @escaping () -> Void, onInstall: @escaping (Firmware) -> Void) {
        self.bankStatus = bankStatus
        self.node = node
        self.onSwapBanks = onSwapBanks
        self.onCancel = onCancel
        self.onInstall = onInstall
        
        //Current Bank Status
        _bank1Active = State(initialValue: bankStatus.currentBank == 1)
        _bank2Active = State(initialValue: bankStatus.currentBank == 2)
        
        //Search the fw names on Catalog
        if let catalogService: CatalogService = Resolver.shared.resolve() {
            if let firmware = catalogService.catalog?.v2Firmware(with: node.deviceId.longHex,
                                                                 firmwareId: bankStatus.fwId1.lowercased()) {
                _bank1FwName = State(initialValue: firmware.compoundName)
                _bank1Firmware = State(initialValue: firmware)
            } else {
                _bank1FwName =  State(initialValue: "Uknown")
                _bank1Firmware = State(initialValue: nil)
            }
            
            if let firmware = catalogService.catalog?.v2Firmware(with: node.deviceId.longHex,
                                                                 firmwareId: bankStatus.fwId2.lowercased()) {
                _bank2FwName = State(initialValue: firmware.compoundName)
                _bank2Firmware = State(initialValue: firmware)
            } else {
                _bank2FwName =  State(initialValue: "Uknown")
                _bank2Firmware = State(initialValue: nil)
            }
        } else {
            _bank1FwName =  State(initialValue: "Uknown")
            _bank1Firmware = State(initialValue: nil)
            _bank2FwName =  State(initialValue: "Uknown")
            _bank2Firmware = State(initialValue: nil)
        }
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            Spacer().frame(height: 8)
            
            if openFwSelection {
                let activeFirmware = bankStatus.currentBank == 1 ? bank1Firmware : bank2Firmware
                
                if let firmware = activeFirmware {
                    FirwmareSelectionDialog(
                        deviceId: node.deviceId.longHex,
                        currentFirmware: firmware,
                        onConfirm: { fw in
                            selectedFirmware = fw
                            openFwSelection = false
                        },
                        onCancel: {
                            openFwSelection = false}
                    )
                }
            } else if showSwapBanksDialog {
                SwapBanksDialogView(onConfirm: {
                    onSwapBanks()
                    showSwapBanksDialog = false
                    onCancel()
                }, onCancel: {
                    showSwapBanksDialog = false
                    //we need to restore the toogle...
                    if(bankStatus.currentBank == 1) {
                        bank2Active = false
                    } else {
                        bank1Active = false
                    }
                })
            } else {
                //Bank1
                VStack(alignment: .leading, spacing: 8) {
                    Toggle("Memory Bank 1", isOn: $bank1Active)
                        .disabled(!toggle1Active)
                        .tint(toggle1Active ? SUIColorLayout.primary.color : .gray)
                    
                    if(bankStatus.currentBank == 1) {
                        Text("Running Firmware:")
                    } else {
                        Text("Firmware Present:")
                    }
                    
                    Text(bank1FwName)
                        .foregroundColor(SUIColorLayout.blueAccent.color)
                        .padding(.leading, 8)
                    
                    if(bankStatus.currentBank != 1) {
                        
                        Button {
                            openFwSelection = true
                        } label: {
                            Label("Try a New Firmware", systemImage: "icloud.and.arrow.down.fill")
                                .padding(8)
                                .foregroundColor(.white)
                                .background(SUIColorLayout.primary.color)
                                .cornerRadius(8)
                        }.frame(maxWidth: .infinity, alignment: .trailing)
                        
                        if let selectedFirmware = selectedFirmware {
                            Text("Selected Firmare")
                            
                            Text(selectedFirmware.compoundName)
                                .foregroundColor(SUIColorLayout.blueAccent.color)
                                .frame(maxWidth: .infinity,alignment: .center)
                                .padding(.leading, 8)
                            
                            if let description = selectedFirmware.description {
                                Text("Description:")
                                
                                Text(description)
                                    .padding(.leading, 8)
                            }
                            
                            Button {
                                onInstall(selectedFirmware)
                            } label: {
                                Text("Install")
                                    .padding(8)
                                    .foregroundColor(.white)
                                    .background(SUIColorLayout.primary.color)
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(8)
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(SUIColorLayout.primary.color, lineWidth: bank1Active ? 2 : 0)
                )
                .padding(8)
                .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
                
                
                //Bank2
                VStack(alignment: .leading, spacing: 8) {
                    Toggle("Memory Bank 2", isOn: $bank2Active)
                        .disabled(!toggle2Active)
                        .tint(toggle2Active ? SUIColorLayout.primary.color : .gray)
                    
                    if(bankStatus.currentBank == 2) {
                        Text("Running Firmware:")
                    } else {
                        Text("Firmware Present:")
                    }
                    
                    Text(bank2FwName)
                        .foregroundColor(SUIColorLayout.blueAccent.color)
                        .frame(maxWidth: .infinity,alignment: .center)
                        .padding(.leading, 8)
                    
                    if(bankStatus.currentBank != 2) {
                        
                        Button {
                            openFwSelection = true
                        } label: {
                            Label("Try a New Firmware", systemImage: "icloud.and.arrow.down.fill")
                                .padding(8)
                                .foregroundColor(.white)
                                .background(SUIColorLayout.primary.color)
                                .cornerRadius(8)
                        }.frame(maxWidth: .infinity, alignment: .trailing)
                        
                        if let selectedFirmware = selectedFirmware {
                            Text("Selected Firmare")
                            
                            Text(selectedFirmware.compoundName)
                                .foregroundColor(SUIColorLayout.blueAccent.color)
                                .frame(maxWidth: .infinity,alignment: .center)
                                .padding(.leading, 8)
                            
                            if let description = selectedFirmware.description {
                                Text("Description:")
                                
                                Text(description)
                                    .padding(.leading, 8)
                            }
                            
                            Button {
                                onInstall(selectedFirmware)
                            } label: {
                                Text("Install")
                                    .padding(8)
                                    .foregroundColor(.white)
                                    .background(SUIColorLayout.primary.color)
                                    .cornerRadius(8)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(8)
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(SUIColorLayout.primary.color, lineWidth: bank2Active ? 2 : 0)
                )
                .padding(8)
                .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
                
                Button {
                    onCancel()
                } label: {
                    Text("Cancel")
                        .padding(8)
                        .foregroundColor(.white)
                        .background(SUIColorLayout.yellow.color)
                        .cornerRadius(8)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .onChange(of: bank1Active) { _, newValue in
            if newValue {
                showSwapBanksDialog = true
            }
        }
        .onChange(of: bank2Active) { _, newValue in
            if newValue {
                showSwapBanksDialog = true
            }
        }
        .onAppear {
            if bank1Active {
                toggle1Active = false
            } else {
                toggle1Active = bank1Firmware != nil
            }
            
            if bank2Active {
                toggle2Active = false
            } else {
                toggle2Active = bank2Firmware != nil
            }
        }
    }
}
