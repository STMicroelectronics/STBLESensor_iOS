//
//  BeamFormingCheck.swift
//  STDemos
//
//  Created by Luca Pezzoni on 17/11/2026.
//

import STBlueSDK

struct BeamFormingCheck {
    let index : Int
    var isChecked : Bool
    var isActive: Bool
    let direction: BeamFormingDirection
}

func fillBeamFormingChecksArray(_ boardType: NodeType) -> [BeamFormingCheck] {
    
    var retArray: [BeamFormingCheck] = [
        BeamFormingCheck(index: 0,
                         isChecked: false,
                         isActive: false,
                         direction: .top),
        BeamFormingCheck(index: 1,
                         isChecked: false,
                         isActive: false,
                         direction: .topRight),
        BeamFormingCheck(index: 2,
                         isChecked: true, //the default direction is right
                         isActive: false,
                         direction: .right),
        BeamFormingCheck(index: 3,
                         isChecked: false,
                         isActive: false,
                         direction: .bottomRight),
        BeamFormingCheck(index: 4,
                         isChecked: false,
                         isActive: false,
                         direction: .bottom),
        BeamFormingCheck(index: 5,
                         isChecked: false,
                         isActive: false,
                         direction: .bottomLeft),
        BeamFormingCheck(index: 6,
                         isChecked: false,
                         isActive: false,
                         direction: .left),
        BeamFormingCheck(index: 7,
                         isChecked: false,
                         isActive: false,
                         direction: .topLeft)
        
    ]
    
    switch boardType {
    case .blueCoin:
        //For Bluecoin all the directions are active
        retArray.indices.forEach { retArray[$0].isActive = true }
    case .nucleo,
            .nucleoF401RE,
            .nucleoL476RG,
            .nucleoF446RE,
            .nucleoL053R8,
            .nucleoU575ZIQ,
            .nucleoU5A5ZJQ:
        //For Nucleo only the right and left one are active
        retArray[2].isActive = true
        retArray[6].isActive = true
    default:
        break
    }
    
    return retArray
}
