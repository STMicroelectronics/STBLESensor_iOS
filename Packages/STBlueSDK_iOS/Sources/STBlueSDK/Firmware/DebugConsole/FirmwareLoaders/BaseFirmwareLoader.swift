//
//  BaseFirmwareLoader.swift
//  
//  Copyright (c) 2022 STMicroelectronics.
//  All rights reserved.
//
//  This software is licensed under terms that can be found in the LICENSE file in
//  the root directory of this software component.
//  If no LICENSE file comes with this software, it is provided AS-IS.
//

import Foundation

internal class BaseFirmwareLoader: DebugConsoleDelegate {

    internal static let ackReps = "\u{01}"
    internal static let timeout: TimeInterval = 1.0
    internal static let finalAckTimeout: TimeInterval = 10.0
    internal static let numberOfBlocksForPackage: Int = 10

    internal let url: URL

    internal let messagesQueue: DispatchQueue
    internal var timeoutWorkItem: DispatchWorkItem?
    internal let packageDelay: UInt64
    internal let firmwareData: Data
    internal let crc: UInt32

    internal var chunkSize: Int = 16

    internal var nodeReadyToReceiveFile = false
    internal var byteSent = 0
    internal var numberOfPackageReceived = 0
    internal var maxMtu: Int
    internal var fotaMaxChunkLength: Int
    internal var otaChunkDivisorConstraint: Int
    internal var callback: FirmwareUpgradeCallback?
    internal var writeError = false

    init(url: URL, firmwareData: Data, packageDelay: UInt, fastFota: Bool, maxMtu: Int, fotaMaxChunkLength: Int, otaChunkDivisorConstraint: Int, callback: FirmwareUpgradeCallback) {
        self.url = url
        self.firmwareData = firmwareData
        self.packageDelay = UInt64(packageDelay) * UInt64(1000000) // Nano seconds
        self.crc = BlueSTM32CRC.getCrc(firmwareData)
        self.maxMtu = maxMtu
        self.callback = callback
        self.fotaMaxChunkLength = fotaMaxChunkLength
        self.otaChunkDivisorConstraint = otaChunkDivisorConstraint

        self.nodeReadyToReceiveFile = false
        self.byteSent = 0
        self.numberOfPackageReceived = 0

        if fastFota {
            chunkSize = maxMtu
            
            
            if (fotaMaxChunkLength<chunkSize) && (fotaMaxChunkLength>0) {
                chunkSize = fotaMaxChunkLength
            }
            
            if otaChunkDivisorConstraint > 0 {
                chunkSize = (chunkSize/otaChunkDivisorConstraint)*otaChunkDivisorConstraint
            }

            STBlueSDK.log(text: "[Firmware upgrade] >>FAST FOTA Debug Console<< chunkLength: \(chunkSize)")
        }

        messagesQueue = DispatchQueue(label: "DebugConsoleFirmwareLoader")
    }

    internal func setupTimeoutWorkItem(console: DebugConsole) {
        timeoutWorkItem?.cancel()
        guard callback != nil else { return }
        let delay = byteSent >= firmwareData.count ? Self.finalAckTimeout : Self.timeout
        timeoutWorkItem = DispatchWorkItem { [weak self, weak console] in
            guard let self, let console, self.callback != nil else { return }
            STBlueSDK.log(text: "[Firmware upgrade] ACK timeout: sent \(self.byteSent)/\(self.firmwareData.count) bytes")
            self.onLoadFail(console: console, error: .trasmissionError)
        }
        guard let work = timeoutWorkItem else { return }
        messagesQueue.asyncAfter(deadline: .now() + delay, execute: work)
    }

    internal func checkCrc(response: String) -> Bool {
        guard let data = response.data(using: .isoLatin1), data.count == 4 else { return false }
        let ackCrc = data.enumerated().reduce(UInt32(0)) { $0 | UInt32($1.element) << (8 * $1.offset) }
        return ackCrc == crc
    }

    internal func onLoadFail(console: DebugConsole, error: FirmwareUpgradeError) {
        guard let callback else { return }
        self.callback = nil
        writeError = true
        timeoutWorkItem?.cancel()
        timeoutWorkItem = nil
        console.removeDelegate(self)
        callback.completion(url, error)
    }

    internal func onLoadComplete(console: DebugConsole) {
        guard let callback else { return }
        self.callback = nil
        timeoutWorkItem?.cancel()
        timeoutWorkItem = nil
        console.removeDelegate(self)
        callback.progress(url, firmwareData.count, firmwareData.count)
        callback.completion(url, nil)
    }

    internal func sendFwPackage(console: DebugConsole) -> Bool {
        return false
    }

    func console(_ console: DebugConsole, didReceiveTerminalMessage message: String) {
        messagesQueue.async { [weak self] in self?.handleTerminalMessage(message, console: console) }
    }

    private func handleTerminalMessage(_ message: String, console: DebugConsole) {
        guard callback != nil else { return }
        if !nodeReadyToReceiveFile {
            if checkCrc(response: message) {
                nodeReadyToReceiveFile = true
                numberOfPackageReceived = 0
                sendNextFwPackage(console: console)
            } else {
                STBlueSDK.log(text: "[Firmware upgrade] Initial CRC acknowledgement mismatch")
                onLoadFail(console: console, error: .trasmissionError)
            }
        } else {
            timeoutWorkItem?.cancel()
            if message == BaseFirmwareLoader.ackReps {
                onLoadComplete(console: console)
            } else {
                STBlueSDK.log(text: "[Firmware upgrade] Board rejected final firmware acknowledgement")
                onLoadFail(console: console, error: .corruptedFile)
            }
        }
    }

    func console(_ console: DebugConsole, didReceiveErrorMessage message: String) {

    }

    func console(_ console: DebugConsole, didSendMessage message: String?, error: Error?) {
        messagesQueue.async { [weak self] in self?.handleSentMessage(message, error: error, console: console) }
    }

    private func handleSentMessage(_ message: String?, error: Error?, console: DebugConsole) {
        guard callback != nil else { return }
        guard error == nil else {
            STBlueSDK.log(text: "[Firmware upgrade] BLE write failed: \(error!.localizedDescription)")
            onLoadFail(console: console, error: .trasmissionError)
            return
        }

        if nodeReadyToReceiveFile {
            if let timeoutWorkItem = timeoutWorkItem {
                timeoutWorkItem.cancel()
            }
            notifyNodeReceivedFwMessage()
            setupTimeoutWorkItem(console: console)
        } else {
            if let message = message,
               let data = message.data(using: .utf8) {
                STBlueSDK.log(text: "\(data.hex)")
            } else {
                STBlueSDK.log(text: "n/a")
            }
        }
    }

}

extension String {
    var decodingUnicodeCharacters: String { applyingTransform(.init("Hex-Any"), reverse: false) ?? "" }
}

private extension BaseFirmwareLoader {
    func notifyNodeReceivedFwMessage() {
        numberOfPackageReceived += 1
        if numberOfPackageReceived % BaseFirmwareLoader.numberOfBlocksForPackage == 0 {
            callback?.progress(url, byteSent, firmwareData.count)
        }
    }
}

internal extension BaseFirmwareLoader {
    func sendNextFwPackage(console: DebugConsole) {
        let when = DispatchTime(uptimeNanoseconds: DispatchTime.now().uptimeNanoseconds + packageDelay)
        messagesQueue.asyncAfter(deadline: when) { [weak self] in

            guard let self = self else { return }

            //mDelegate is set to nil in case of error
            guard self.callback != nil, !self.writeError else { return }
            if self.sendFwPackage(console: console) {
                self.sendNextFwPackage(console: console)
            }
        }
    }
}
