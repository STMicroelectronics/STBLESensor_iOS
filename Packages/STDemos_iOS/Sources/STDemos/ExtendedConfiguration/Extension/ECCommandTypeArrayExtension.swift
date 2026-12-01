//
//  ECCommandTypeArrayExtension.swift
//  STDemos
//
//  Created by Luca Pezzoni on 20/11/2026.
//

import Foundation
import STBlueSDK

extension [ECCommandType] {
    var boardReportNotEmpty: Bool {
        self.contains(.UID) || self.contains(.versionFw) || self.contains(.info) || self.contains(.help) || self.contains(.powerStatus)
    }
    
    var boardSecurityNotEmpty: Bool {
        self.contains(.changePIN) || self.contains(.clearDB)
    }
    
    var boardControlNotEmpty: Bool {
        self.contains(.DFU) || self.contains(.off) || self.contains(.readBankStatus) || self.contains(.bankSwap)
    }
    
    var boardSettingsNotEmpty: Bool {
        self.contains(.setName) || self.contains(.readCustomCommand) || self.contains(.setTime) || self.contains(.setDate) || self.contains(.setWiFi)
    }
}
