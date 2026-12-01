//
//  ControlLedFeature.swift
//  
//  Copyright (c) 2022 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import Foundation

public class ControlLedFeature: BaseFeature<Data>, CommandFeature {
    
    public required init(name: String, type: FeatureType) {
        super.init(name: name, type: type)
        isDataNotifyFeature = false
    }
    
    public var commands: [FeatureCommandType] = [
        ControlLedCommand.switchOnLed,
        ControlLedCommand.switchOffLed
    ]
    
    override func extractData<T>(with timestamp: UInt64, data: Data, offset: Int) -> FeatureExtractDataResult<T> {
        return (FeatureSample(with: timestamp, data: nil, rawData: data), 0)
    }

    public override func parse(commandResponse response: FeatureCommandResponse) ->
        FeatureCommandResponse {
            return response
    }
}
