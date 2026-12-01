//
//  BodySensorLocationData.swift
//
//  Copyright (c) 2022 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import Foundation

public struct BodySensorLocationData {
    
    public let locationCode: FeatureField<UInt8>
    
    
    init(with data: Data, offset: Int) {
        
        let locationCode = data.extractUInt8(fromOffset: 0)
        
        self.locationCode = FeatureField<UInt8>(name: "Body Sensor Location",
                                                uom: "",
                                                min: 0,
                                                max: UInt8.max,
                                                value: locationCode)
        
    }
    
}


extension BodySensorLocationData: Loggable {
    public var logHeader: String {
        "\(locationCode.logHeader)"
    }
    
    public var logValue: String {
        "\(locationCode.logValue)"
    }
    
}
extension BodySensorLocationData: CustomStringConvertible {
    public var description: String {
        "Body Sensor Location: \(locationCode.value ?? 0)"
    }
}

