//
//  NEAIClassificationClassView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 18/11/2026.
//

import SwiftUI
import STUI

public struct NEAIClassification1ClassProgressView: View {
    
    let mostProbableClassValue: UInt8?
    let classNum: UInt8
    let probValue: UInt8
    let itemColor: Color
    
    
    init (mostProbableClassValue: UInt8?, classNum: UInt8, probValue: UInt8) {
        self.mostProbableClassValue = mostProbableClassValue
        self.classNum = classNum
        self.probValue = probValue
        self.itemColor = mostProbableClassValue == classNum ? SUIColorLayout.green.color : SUIColorLayout.primary.color
    }
    
    public var body: some View {

        HStack{
            Text("CL \(classNum) \(probValue)% :")
                .foregroundColor(itemColor)
            
            ProgressView(value: Double(probValue)/100.0)
                .tint(itemColor)
        }.frame(maxWidth: .infinity)
    }
}
