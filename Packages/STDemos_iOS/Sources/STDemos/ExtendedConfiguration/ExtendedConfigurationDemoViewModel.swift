//
//  ExtendedConfigurationDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 19/11/2026.
//

import Foundation
import STBlueSDK
import STCore

class ExtendedConfigurationDemoViewModel: ObservableObject {
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    @Published var uid: String = ""
    
    @Published var availableCommands: [ECCommandType] = []
    @Published var customCommands: [ECCustomCommand] = []
    @Published var model: [ECCommandSection] = []
    
    var dialogContent: DialogContent = DialogContent()
    @Published var showDialogContent = false
    
    @Published var showSetNewNameDialog = false
    @Published var showSetNewPINDialog = false
    @Published var showSwapBankDialog = false
    @Published var showWiFiDialog = false
    
    @Published var showAlert = false
    @Published var messageAlert: String = ""
    
    @Published var customCommandForDialog: ECCustomCommand? = nil
    @Published var bankStatus: BankStatusResponse? = nil
    
    @Published var selectedDestination: Destination?
    
    enum Destination: Identifiable, Hashable {
        case firmwareUpgrade(SUIFirmwareSelect)

        var id: String {
            switch self {
            case .firmwareUpgrade(let configuration): return "firmwareUpgrade_\(configuration.id)"
            }
        }
    }
    
    func openFirmwareUpgrade(
        firmware: Firmware? = nil,
        isMandatory: Bool = false,
        completion: ((Bool) -> Void)? = nil
    ) {

        Task { @MainActor in
            await Task.yield()
            selectedDestination = .firmwareUpgrade(
                SUIFirmwareSelect(
                    node: node,
                    firmware: firmware,
                    isMandatory: isMandatory,
                    completion: completion
                )
            )
        }
    }
    
    func readSupportedCommands() {
        BlueManager.shared.sendECCommand(.readCommand, to: node)
    }
    
    func sendCustomCommand(_ command: ECCustomCommand) {
        switch command.type {
        case .void:
            BlueManager.shared.sendECCommand(command.name, to:node)
            self.messageAlert = "Command \(command.name) Sent to Board"
            self.showAlert = true
        default:
            self.customCommandForDialog = command
        }
    }
    
    func setNameCommand(_ name: String) {
        BlueManager.shared.sendECCommand(.setName, string: name, to: node)
        self.messageAlert = "The Board will change the name after the disconnection"
        self.showAlert = true
    }
    
    func setChangePinCommand(_ newPin: String) {
        BlueManager.shared.sendECCommand(.changePIN, string: newPin, to: node)
        self.messageAlert = "The Board will change the connection PIN after the disconnection"
        self.showAlert = true
    }
    
    func swapBanks() {
        BlueManager.shared.sendECCommand(.bankSwap, to: node)
        self.messageAlert = "The Board will reboot after the disconnection"
        self.showAlert = true
    }
    
    
    func setWifiCommand( wiFiSettings: WiFiSettings) {
        BlueManager.shared.sendECCommand(.setWiFi, json: wiFiSettings, to: node)
        self.messageAlert = "Wi-Fi Credential Sent to Board"
        self.showAlert = true
    }
    
    
    func sendCustomCommand(_ command: ECCustomCommand, string: String) {
        BlueManager.shared.sendECCommand(command.name, string: string, to: node)
        self.messageAlert = "Command \(command.name) <\(string)> Sent to Board"
        self.showAlert = true
    }
    
    func sendCustomCommand(_ command: ECCustomCommand, int: Int) {
        BlueManager.shared.sendECCommand(command.name, int: int, to: node)
        self.messageAlert = "Command \(command.name) <\(int)> Sent to Board"
        self.showAlert = true
    }
    
    
    func sendCommand(_ command: ECCommandType) {
        switch command {
        case .UID, .versionFw, .info, .help, .powerStatus, .clearDB, .DFU, .off, .readCustomCommand, .readBankStatus:
            BlueManager.shared.sendECCommand(command, to: node)
        case .setName:
            self.showSetNewNameDialog = true
        case .setTime:
            BlueManager.shared.sendECCommand(.setTime,
                                             string: Date().nowTimeFormattedForBoard,
                                             to: node)
        case .setDate:
            BlueManager.shared.sendECCommand(.setDate,
                                             string: Date().nowDateFormattedForBoard,
                                             to: node)
        case .changePIN:
            self.showSetNewPINDialog = true
        case .bankSwap:
            self.showSwapBankDialog = true
        case .setWiFi:
            self.showWiFiDialog = true
        default:
            break
        }
    }
    
    func commandListUpdated(_ sectionsAvailable: [ECCommandType]) {
        availableCommands = sectionsAvailable
        
        reloadModels()
        
        if uid.isEmpty {
            sendCommand(.UID)
        }
        
    }
    
    func reloadModels() {
        model = [ .boardReport, .boardSecurity, .boardControl, .boardSettings ]
        
        if !customCommands.isEmpty {
            model.append(.customCommands)
        }
    }
    
    func manageResponse(response: ECResponse) {
        guard let type = response.type else { return }
        
        let alertTitle = type.title.localized
        
        switch type {
        case .readCommand:
            commandListUpdated(response.availableCommands)
            
        case .UID:
            let newUID = response.UID ?? ""
            if uid.isEmpty {
                uid = newUID
            } else {
                self.dialogContent = DialogContent(title: alertTitle, message: newUID)
                self.showDialogContent = true
            }
            
        case .versionFw, .info, .help, .powerStatus:
            self.dialogContent = DialogContent(title: alertTitle, message: response.stringValue ?? "")
            self.showDialogContent = true
            
        case .readCustomCommand:
            customCommands = response.customCommands ?? []
            reloadModels()
            
        case .readBankStatus:
            self.bankStatus = response.bankStatus
        default:
            break
        }
    }
}
