//
//  PianoDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 04/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI
import STCore

public struct PianoDemoView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var delegateHandler: PianoBlueDelegateHandler?
    @State private var touchedSound: Int8?
    
    var pianoKeyboard = PianoKeyboard()
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    // Only one key can be active at a time.
    @State private var activeKey: PianoKey? = nil
    
    public var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let keyHeight = height / CGFloat(PianoKeyboard.numberWhiteKeys)
            
            ZStack {
                // White Keys
                ForEach(0..<PianoKeyboard.numberWhiteKeys, id: \.self) { key in
                    let currentWhiteKey = pianoKeyboard.whiteKeys[key]
                    let isPressed = (activeKey?.sound == currentWhiteKey.sound)
                    
                    Rectangle()
                        .fill(isPressed ? SUIColorLayout.yellow.color : Color.white)
                        .frame(width: width, height: keyHeight)
                        .border(Color.black, width: 1)
                        .position(x: width * 0.5, y: CGFloat(key) * keyHeight + keyHeight * 0.5)
                }
                
                // Black Keys
                ForEach(0..<PianoKeyboard.numberWhiteKeys, id: \.self) { key in
                    if let blackIndex = pianoKeyboard.blackKeyIndex(for: key) {
                        let currentBlackKey = pianoKeyboard.blackKeys[blackIndex]
                        let isPressed = (activeKey?.sound == currentBlackKey.sound)
                        
                        if(isPressed) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(SUIColorLayout.yellow.color)
                                .frame(width: width * 0.6, height: keyHeight * 0.7)
                                .border(Color.white, width: 1)
                                .position(x: width * 0.7, y: CGFloat(key) * keyHeight + keyHeight)
                        } else {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.black)
                                .frame(width: width * 0.6, height: keyHeight * 0.7)
                                .border(Color.white, width: 1)
                                .position(x: width * 0.7, y: CGFloat(key) * keyHeight + keyHeight)
                            
                            
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.gray)
                                .frame(width: width * 0.55, height: keyHeight*0.4)
                                .position(x: width * 0.725, y: CGFloat(key) * keyHeight + keyHeight)
                        }
                    }
                }
            }
            .frame(width: width, height: height)
            .border(Color.black, width: 2)
            .overlay {
                PianoTouchOverlay(
                    onTouchChanged: { location in
                        handleTouch(location, width: width, keyHeight: keyHeight)
                    },
                    onTouchEnded: {
                        activeKey = nil
                        touchedSound = nil
                    }
                )
            }
        }
        .padding(4)
        // Hides the native back button and disables the swipe gesture
        .navigationBarBackButtonHidden(true)
        // Adds back a custom tap-only back button
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                    }
                }
            }
        }
        .onChange(of: activeKey?.sound) { _,sound in
            if let sound {
                delegateHandler?.sendPianoCommand(PianoCommand.start(key: sound))
            } else {
                delegateHandler?.sendPianoCommand(PianoCommand.stop)
            }
        }
        .onAppear {
            delegateHandler = PianoBlueDelegateHandler(node: node)
            if let delegateHandler = delegateHandler {
                BlueManager.shared.addDelegate(delegateHandler)
            }
        }
        .onDisappear {
            if let delegateHandler = delegateHandler {
                BlueManager.shared.removeDelegate(delegateHandler)
            }
        }
    }
    
    private func handleTouch(_ location: CGPoint, width: CGFloat, keyHeight: CGFloat) {
        var foundKey: PianoKey? = nil
        
        // Keep black keys priority so visual overlap behaves like a real keyboard.
        for key in 0..<PianoKeyboard.numberWhiteKeys {
            if let blackIndex = pianoKeyboard.blackKeyIndex(for: key) {
                let blackKeyHeight = keyHeight * 0.7
                let yMin = CGFloat(key) * keyHeight + (keyHeight * 0.5)
                let yMax = yMin + blackKeyHeight
                let xMin: CGFloat = width * 0.4
                let xMax: CGFloat = width
                
                if location.x >= xMin && location.x <= xMax && location.y >= yMin && location.y <= yMax {
                    foundKey = pianoKeyboard.blackKeys[blackIndex]
                    break
                }
            }
        }
        
        if foundKey == nil {
            for key in 0..<PianoKeyboard.numberWhiteKeys {
                let yMin = CGFloat(key) * keyHeight
                let yMax = yMin + keyHeight
                let xMin: CGFloat = 0
                let xMax = width
                
                if location.x >= xMin && location.x <= xMax && location.y >= yMin && location.y <= yMax {
                    foundKey = pianoKeyboard.whiteKeys[key]
                    break
                }
            }
        }
        
        activeKey = foundKey
        touchedSound = foundKey?.sound
    }
}

private struct PianoTouchOverlay: UIViewRepresentable {
    
    let onTouchChanged: (CGPoint) -> Void
    let onTouchEnded: () -> Void
    
    func makeUIView(context: Context) -> TouchTrackingView {
        let view = TouchTrackingView()
        view.backgroundColor = .clear
        view.onTouchChanged = onTouchChanged
        view.onTouchEnded = onTouchEnded
        return view
    }
    
    func updateUIView(_ uiView: TouchTrackingView, context: Context) {
        uiView.onTouchChanged = onTouchChanged
        uiView.onTouchEnded = onTouchEnded
    }
}

private final class TouchTrackingView: UIView {
    
    var onTouchChanged: ((CGPoint) -> Void)?
    var onTouchEnded: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        isMultipleTouchEnabled = false
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let location = touches.first?.location(in: self) else { return }
        onTouchChanged?(location)
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let location = touches.first?.location(in: self) else { return }
        onTouchChanged?(location)
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        onTouchEnded?()
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        onTouchEnded?()
    }
}

class PianoBlueDelegateHandler: NSObject, BlueDelegate {
    
    var node: Node
    
    init(node: Node) {
        self.node = node
    }
    
    func sendPianoCommand(_ command: PianoCommand) {
        if let pianoFeature = node.characteristics.first(with: PianoFeature.self) {
            
            BlueManager.shared.sendCommand(
                FeatureCommand(
                    type: command,
                    data: command.payload
                ),
                to: node,
                feature: pianoFeature
            )
            Logger.debug(text: command.description)
        }
    }
    
    func manager(_ manager: BlueManager, discoveringStatus isDiscovering: Bool) {}
    func manager(_ manager: BlueManager, didDiscover node: Node) {}
    func manager(_ manager: BlueManager, didRemoveDiscovered nodes: [Node]) {}
    
    func manager(_ manager: BlueManager, didChangeStateFor node: Node) {}
    
    func manager(_ manager: BlueManager, didReceiveCommandResponseFor node: Node, feature: Feature, response: FeatureCommandResponse) {}
    func manger(_ service: BlueManager, receivedDebugConsoleDataFor node: Node, data: Data) {}
    func manager(_ manager: BlueManager, didUpdateValueFor node: Node, feature: Feature, sample: AnyFeatureSample?) {}
}
