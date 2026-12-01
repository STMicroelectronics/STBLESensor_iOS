//
//  FirwmareSelectionDialog.swift
//  STDemos
//
//  Created by Luca Pezzoni on 23/11/2026.
//

import SwiftUI
import STUI
import STBlueSDK
import STCore

public struct FirwmareSelectionDialog: View {
    private let onConfirm: (Firmware) -> Void
    private let onCancel: () -> Void
    private let deviceId: String
    private let currentFirmware: Firmware
    
    @State private var selectedFw: Firmware? = nil
    @State private var selectedFwIndex: Int = 0
    @State private var latestVersion: Bool = true
    @State private var listOfCompatibleFw: [Firmware] = []
    
    public init(
        deviceId: String,
        currentFirmware: Firmware,
        onConfirm: @escaping (Firmware) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.deviceId = deviceId
        self.currentFirmware = currentFirmware
        self.onConfirm = onConfirm
        self.onCancel = onCancel
    }
    
    // Keep one firmware per name, choosing the one with the highest version.
    private func latestFirmwareByName(from firmwares: [Firmware]) -> [Firmware] {
        var latestByName: [String: Firmware] = [:]
        var orderedNames: [String] = []
        
        for firmware in firmwares {
            let nameKey = String(describing: firmware.name)
            
            if latestByName[nameKey] == nil {
                orderedNames.append(nameKey)
                latestByName[nameKey] = firmware
                continue
            }
            
            if let current = latestByName[nameKey],
               String(describing: firmware.version).compare(String(describing: current.version), options: [.numeric, .caseInsensitive]) == .orderedDescending {
                latestByName[nameKey] = firmware
            }
        }
        
        return orderedNames.compactMap { latestByName[$0] }
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Select One Firwmware")
                .font(.title)
                .foregroundColor(SUIColorLayout.primary.color)
                .frame(maxWidth: .infinity, alignment: .center)
            
            
            HStack (spacing: 8) {
                Text("Show only latest")
                    .font(.footnote)
                    .foregroundColor(SUIColorLayout.primary.color)
                Toggle(isOn: $latestVersion) {}
                    .tint(SUIColorLayout.primary.color)
                    .labelsHidden()
            }.frame(maxWidth: .infinity, alignment: .trailing)
            
            if !listOfCompatibleFw.isEmpty {
                SwiftUI.Picker("Firmware", selection: $selectedFwIndex) {
                    ForEach(Array(listOfCompatibleFw.enumerated()), id: \.offset) { index, item in
                        Text(item.compoundName)
                            .tag(index)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: selectedFwIndex) { _, newIndex in
                    guard listOfCompatibleFw.indices.contains(newIndex) else {
                        selectedFw = nil
                        return
                    }
                    selectedFw = listOfCompatibleFw[newIndex]
                }
            }
            
            HStack(spacing: 12) {
                
                Button {
                    onCancel()
                } label: {
                    Text("Cancel")
                        .padding(8)
                        .foregroundColor(.white)
                        .background(SUIColorLayout.yellow.color)
                        .cornerRadius(8)
                }
                
                
                Spacer()
                
                if let fw = selectedFw {
                    Button {
                        onConfirm(fw)
                    } label: {
                        Text("Ok")
                            .padding(.horizontal,16)
                            .padding(.vertical,8)
                            .foregroundColor(.white)
                            .background(SUIColorLayout.primary.color)
                            .cornerRadius(8)
                    }
                }
                
            }
            .padding(.top, 4)
        }
        .onChange(of: latestVersion) {_, latestVersion in
            if let catalogService: CatalogService = Resolver.shared.resolve(),
               let firmwares = catalogService.catalog?.availableV2Firmwares(with: deviceId, currentFirmware: currentFirmware, enabledFirmwares: nil) {
                
                if latestVersion {
                    // Keep only one firmware per name, using the highest version.
                    listOfCompatibleFw = latestFirmwareByName(from: firmwares)
                    selectedFwIndex = 0
                    selectedFw = listOfCompatibleFw.first
                } else {
                    listOfCompatibleFw = firmwares
                    selectedFwIndex = 0
                    selectedFw = firmwares.first
                }
                
            }
        }
        .onAppear() {
            if let catalogService: CatalogService = Resolver.shared.resolve(),
               let firmwares = catalogService.catalog?.availableV2Firmwares(with: deviceId, currentFirmware: currentFirmware, enabledFirmwares: nil) {
                // Keep only one firmware per name, using the highest version.
                latestVersion = true
                listOfCompatibleFw = latestFirmwareByName(from: firmwares)
                selectedFwIndex = 0
                selectedFw = listOfCompatibleFw.first
            }
            
        }
        .padding()
    }
}
