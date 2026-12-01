//
//  CustomCommandDialogView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 20/11/2026.
//

import SwiftUI
import STUI
import STBlueSDK

public struct CustomCommandDialogView: View {
    private let onConfirmString: (String) -> Void
    private let onConfirmInteger: (Int) -> Void
    private let onCancel: () -> Void
    
    private var  customCommand: ECCustomCommand
    
    @State private var stringValue: String = ""
    @State private var intValue: Int
    @State private var booleanValue: Bool = false
    @State private var enumIntegerValue: Int
    @State private var enumStringValue: String
    @FocusState private var isIntegerFieldFocused: Bool
    
    
    public init(
        customCommand: ECCustomCommand,
        onConfirmString: @escaping (String) -> Void,
        onConfirmInteger: @escaping (Int) -> Void,
        onCancel: @escaping () -> Void
    ) {
        //self._customCommand = State(initialValue: customCommand)
        self.customCommand = customCommand
        self.onConfirmString = onConfirmString
        self.onConfirmInteger = onConfirmInteger
        self.onCancel = onCancel
        
        if(customCommand.type == .integer) {
            self._intValue = State(initialValue: customCommand.defaultValue ?? 0)
        } else {
            self._intValue = State(initialValue: 0)
        }
        
        if customCommand.type == .enumInteger {
            let values = customCommand.integerValues ?? []
            let defaultValue = customCommand.defaultValue ?? 0
            let initialValue = values.contains(defaultValue) ? defaultValue : (values.first ?? 0)
            self._enumIntegerValue = State(initialValue: initialValue)
        } else {
            self._enumIntegerValue = State(initialValue: 0)
        }
        
        if customCommand.type == .enumString {
            let values = customCommand.stringValues ?? []
            let initialValue = values.first ?? ""
            self._enumStringValue = State(initialValue: initialValue)
        } else {
            self._enumStringValue = State(initialValue: "")
        }
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(customCommand.name)
                .bold()
                .foregroundColor(SUIColorLayout.primary.color)
            if let note = customCommand.note {
                Text(note)
                    .font(.caption)
                    .foregroundColor(SUIColorLayout.stGray3.color)
                    .multilineTextAlignment(.leading)
            }
            
            switch customCommand.type {
            case .integer:
                SwiftUI.TextField("Integer", value: $intValue, format: .number)
                    .keyboardType(.numberPad)
                    .focused($isIntegerFieldFocused)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Text("Must be between \(customCommand.minValue)<=\(intValue)<=\(customCommand.maxValue)")
                    .font(.caption)
                    .foregroundColor(isValid ? SUIColorLayout.primary.color : SUIColorLayout.red.color)
                    .padding(.trailing, 8)
            case .string:
                SwiftUI.TextField("String", text: $stringValue)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Text("Must be between \(customCommand.minValue)<=\(stringValue.count)<=\(customCommand.maxValue) characters")
                    .font(.caption)
                //.foregroundStyle(.secondary)
                    .foregroundColor(isValid ? SUIColorLayout.primary.color: SUIColorLayout.red.color)
                    .padding(.trailing,8)
            case .bool:
                
                HStack (spacing: 8) {
                    Text("False")
                        .font(.footnote)
                        .foregroundColor(SUIColorLayout.primary.color)
                    Toggle(isOn: $booleanValue) {}
                        .tint(SUIColorLayout.primary.color)
                        .labelsHidden()
                    Text("True")
                        .font(.footnote)
                        .foregroundColor(SUIColorLayout.primary.color)
                }.frame(maxWidth: .infinity, alignment: .center)
                
            case .enumString:
                HStack(spacing: 8) {
                    Text("Selected:")
                    SwiftUI.Picker("Value", selection: $enumStringValue) {
                        ForEach(customCommand.stringValues ?? [], id: \.self) { item in
                            Text(item).tag(item)
                        }
                    }
                }
                .pickerStyle(.menu)
            case .enumInteger:
                HStack(spacing: 8) {
                    Text("Selected:")
                    SwiftUI.Picker("Value", selection: $enumIntegerValue) {
                        ForEach(customCommand.integerValues ?? [], id: \.self) { item in
                            Text("\(item)").tag(item)
                        }
                    }
                }
                .pickerStyle(.menu)
            case .void:
                //Should not happen... in theory
                Text("This command does not require any input")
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
                
                Button {
                    switch customCommand.type {
                    case .bool:
                        onConfirmString(booleanValue ? "true" : "false")
                    case .string:
                        onConfirmString(stringValue)
                    case .enumString:
                        onConfirmString(enumStringValue)
                    case .integer:
                        onConfirmInteger(intValue)
                    case .enumInteger:
                        onConfirmInteger(enumIntegerValue)
                    default:
                        //In theory this is never reached...
                        //This call to onCancel it's just a fallback
                        onCancel()
                    }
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
        .toolbar {
            if isIntegerFieldFocused {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("-") {
                        intValue = -abs(intValue)
                    }
                    Button("+") {
                        intValue = abs(intValue)
                    }
                }
            }
        }
    }
    
    private var isValid: Bool {
        switch customCommand.type {
        case .integer:
            customCommand.isValidInt(intValue)
        case .string:
            customCommand.isValidString(stringValue)
        default:
            true
        }
    }
}
