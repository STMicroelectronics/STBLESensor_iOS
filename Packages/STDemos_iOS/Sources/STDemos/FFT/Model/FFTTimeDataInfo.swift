//
//  FFTTimeDataInfo.swift
//  STDemos
//
//  Created by Luca Pezzoni on 30/10/2026.
//

public struct FFTTimeDataInfo {
    public let accX: String?
    public let accY: String?
    public let accZ: String?
    public let speedX: String?
    public let speedY: String?
    public let speedZ: String?

    public init(accX: String?, accY: String?, accZ: String?,
                speedX: String?, speedY: String?, speedZ: String?) {
        self.accX = accX
        self.accY = accY
        self.accZ = accZ
        self.speedX = speedX
        self.speedY = speedY
        self.speedZ = speedZ
    }
}
