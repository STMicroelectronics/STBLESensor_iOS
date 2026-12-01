//
//  SetNewPINDialogView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 20/11/2026.
//

import SwiftUI
import STUI

public struct SetNewPINDialogView: View {
    private let fixedLength = 4
    private let onConfirm: (String) -> Void
    private let onCancel: () -> Void
    @State private var newPin: String = ""

    public init(
        onConfirm: @escaping (String) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.onConfirm = onConfirm
        self.onCancel = onCancel
    }

    private var remainingDigits: Int {
        fixedLength - newPin.count
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Set New PIN")
                .bold()
                .foregroundColor(SUIColorLayout.primary.color)

            SwiftUI.TextField("New PIN", text: $newPin)
                .keyboardType(.numberPad)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onChange(of: newPin) { _, newValue in
                    let digitsOnly = newValue.filter(\.isNumber)
                    if digitsOnly.count > fixedLength {
                        newPin = String(digitsOnly.prefix(fixedLength))
                    } else if digitsOnly != newValue {
                        newPin = digitsOnly
                    }
                }

            Text("Remaining digits: \(remainingDigits)/\(fixedLength)")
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
                    onConfirm(newPin)
                } label: {
                    Text("Ok")
                        .padding(.horizontal,16)
                        .padding(.vertical,8)
                        .foregroundColor(.white)
                        .background(newPin.count != fixedLength ? SUIColorLayout.stGray3.color : SUIColorLayout.primary.color)
                        .cornerRadius(8)
                }
                .disabled(newPin.count != fixedLength)

            }
            .padding(.top, 4)
        }
        .padding()
    }
}
