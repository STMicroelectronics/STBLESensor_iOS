//
//  SetNewNameDialogView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 20/11/2026.
//

import SwiftUI
import STUI

public struct SetNewNameDialogView: View {
    private let maxLength = 7
    private let onConfirm: (String) -> Void
    private let onCancel: () -> Void
    @State private var name: String = ""
    private let initialName: String

    public init(
        initialName: String = "",
        onConfirm: @escaping (String) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.onConfirm = onConfirm
        self.onCancel = onCancel
        self.initialName = initialName
    }

    private var remainingCharacters: Int {
        maxLength - name.count
    }

    private var namePaddedTo7Char: String {
        guard name.count < maxLength else { return name }
        return name + String(repeating: " ", count: maxLength - name.count)
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Set New Name")
                .bold()
                .foregroundColor(SUIColorLayout.primary.color)

            SwiftUI.TextField(self.initialName, text: $name)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onChange(of: name) { _, newValue in
                    if newValue.count > maxLength {
                        name = String(newValue.prefix(maxLength))
                    }
                }

            Text("Remaining characters: \(remainingCharacters)/\(maxLength)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.trailing,8)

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
                    onConfirm(namePaddedTo7Char)
                } label: {
                    Text("Ok")
                        .padding(.horizontal,16)
                        .padding(.vertical,8)
                        .foregroundColor(.white)
                        .background(name.isEmpty ? SUIColorLayout.stGray3.color : SUIColorLayout.primary.color)
                        .cornerRadius(8)
                }.disabled(name.isEmpty)

            }
            .padding(.top, 4)
        }
        .padding()
    }
}
