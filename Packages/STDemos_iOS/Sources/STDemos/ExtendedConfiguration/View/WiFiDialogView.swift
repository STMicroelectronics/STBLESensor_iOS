//
//  WiFiDialogView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 20/11/2026.
//

import SwiftUI
import STUI
import STBlueSDK

public struct WiFiDialogView: View {
    private let onConfirm: (WiFiSettings) -> Void
    private let onCancel: () -> Void
    
    @State private var ssid: String = ""
    @State private var password: String = ""
    @State private var selectedSecurityType: WiFiSettings.WiFiSecurity = .OPEN
    
    
    public init(
        onConfirm: @escaping (WiFiSettings) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.onConfirm = onConfirm
        self.onCancel = onCancel
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Set Wi-Fi Credentials")
                .bold()
                .foregroundColor(SUIColorLayout.primary.color)
            
            Text("SSID:")
            
            SwiftUI.TextField("SSID", text: $ssid)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            Text("Password:")
            SwiftUI.SecureField("Password", text: $password)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            HStack (spacing: 8) {
                Text("Security:")
                SwiftUI.Picker("Security Type", selection: $selectedSecurityType) {
                    ForEach(WiFiSettings.WiFiSecurity.allCases, id: \.self) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
            }
            .pickerStyle(.menu)
            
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
                
                Button {
                    onConfirm(
                        WiFiSettings(
                            enable: true,
                            ssid: ssid,
                            password: password,
                            securityType: selectedSecurityType
                        )
                    )
                } label: {
                    Text("Ok")
                        .padding(.horizontal,16)
                        .padding(.vertical,8)
                        .foregroundColor(.white)
                        .background(isValid ? SUIColorLayout.primary.color: SUIColorLayout.stGray3.color)
                        .cornerRadius(8)
                }
                .disabled(!isValid)
                
            }
            .padding(.top, 4)
        }
        .padding()
    }
    
    private var isValid: Bool {
        !ssid.isEmpty &&
        !password.isEmpty
    }
}
