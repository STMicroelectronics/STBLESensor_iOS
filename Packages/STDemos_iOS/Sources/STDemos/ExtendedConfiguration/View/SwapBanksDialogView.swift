//
//  SwapBanksDialogView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 20/11/2026.
//

import SwiftUI
import STUI

public struct SwapBanksDialogView: View {
    private let onConfirm: () -> Void
    private let onCancel: () -> Void

    public init(
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.onConfirm = onConfirm
        self.onCancel = onCancel
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Swap Banks")
                .font(.title)
                .foregroundColor(SUIColorLayout.primary.color)
                .frame(maxWidth: .infinity, alignment: .center)


            Text("Do you want to swap the Firmware?")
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
                    onConfirm()
                } label: {
                    Text("Ok")
                        .padding(.horizontal,16)
                        .padding(.vertical,8)
                        .foregroundColor(.white)
                        .background(SUIColorLayout.primary.color)
                        .cornerRadius(8)
                }

            }
            .padding(.top, 4)
        }
        .padding()
    }
}
