//
//  AccelerationEventMultiEventsView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 06/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI

public struct AccelerationEventMultiEventsView: View {
    
    let accEventWithTimeStamp: AccelerationEventWithTimestampType
    let steps: UInt16
    let supportedEventTypes : [AccelerationEventCommand]
    
    @State private var scaleOrientation: CGFloat = 1
    @State private var scaleTap: CGFloat = 1
    @State private var scaleDoubleTap: CGFloat = 1
    @State private var scalePedometer: CGFloat = 1
    @State private var scaleFreeFall: CGFloat = 1
    @State private var scaleTilt: CGFloat = 1
    
    let orientationAlpha: Double
    let tapAlpha: Double
    let doubelTapAlpha: Double
    let tiltAlpha: Double
    let freeFallAlpha: Double
    let pedometerAlpha: Double
    
    init(accEventWithTimeStamp: AccelerationEventWithTimestampType, steps: UInt16,supportedEventTypes : [AccelerationEventCommand]) {
        self.accEventWithTimeStamp = accEventWithTimeStamp
        self.steps = steps
        self.supportedEventTypes = supportedEventTypes
        
        self.orientationAlpha = supportedEventTypes.hasOrientation() ? 1.0 : 0.2
        self.tapAlpha = supportedEventTypes.hasSingleTap() ? 1.0 : 0.2
        self.doubelTapAlpha = supportedEventTypes.hasDoubleTap() ? 1.0 : 0.2
        self.tiltAlpha = supportedEventTypes.hasTilt() ? 1.0 : 0.2
        self.freeFallAlpha = supportedEventTypes.hasFreeFall() ? 1.0 : 0.2
        self.pedometerAlpha = supportedEventTypes.hasPedometer() ? 1.0 : 0.2
        
    }
    
    public var body: some View {
        VStack (alignment: .center) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .center, spacing: 8) {
                    //Orientation
                    if let orientationImageString = accEventWithTimeStamp.event.getImage() {
                        // if it's one orientation event... put the right image
                        Image(orientationImageString, bundle: .module)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                            .foregroundColor(SUIColorLayout.primary.color)
                            .scaleEffect(scaleOrientation)
                    } else  {
                        // otherwise put the default image
                        Image(AccelerationEventCommand.orientation(enabled: true).getImage(), bundle: .module)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                            .foregroundColor(SUIColorLayout.primary.color)
                            .opacity(orientationAlpha)
                    }
                    Text("Orientation")
                    
                    Spacer().frame(height: 16)
                    
                    //Tap
                    Image(AccelerationEventCommand.singleTap(enabled: true).getImage(), bundle: .module)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .scaleEffect(scaleTap)
                        .foregroundColor(SUIColorLayout.primary.color)
                        .opacity(tapAlpha)
                    
                    Text("Tap")
                    
                    
                    //Double Tap
                    Image(AccelerationEventCommand.doubleTap(enabled: true).getImage(), bundle: .module)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .scaleEffect(scaleDoubleTap)
                        .foregroundColor(SUIColorLayout.primary.color)
                        .opacity(doubelTapAlpha)
                    
                    Text("Double Tap")
                    
                }
                .frame(maxWidth: .infinity)
                
                VStack(alignment: .center, spacing: 8) {
                    // Step
                    Image(AccelerationEventCommand.pedometer(enabled: true).getImage(), bundle: .module)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .scaleEffect(scalePedometer)
                        .foregroundColor(SUIColorLayout.primary.color)
                        .opacity(pedometerAlpha)
                    
                    if (steps==0) {
                        Text("0 Steps")
                            .opacity(pedometerAlpha)
                    } else {
                        Text("\(steps) Steps")
                            .contentTransition(.numericText(value: Double(steps)))
                            .animation(.easeInOut(duration: 0.3), value: steps)
                            .opacity(pedometerAlpha)
                    }
                    
                    Spacer().frame(height: 16)
                    
                    //Free Fall
                    Image(AccelerationEventCommand.freeFall(enabled: true).getImage(), bundle: .module)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .scaleEffect(scaleFreeFall)
                        .foregroundColor(SUIColorLayout.primary.color)
                        .opacity(freeFallAlpha)
                    
                    Text("Free Fall")
                    
                    Spacer().frame(height: 16)
                    
                    //Tilt
                    Image(AccelerationEventCommand.tilt(enabled: true).getImage(), bundle: .module)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .scaleEffect(scaleTilt)
                        .foregroundColor(SUIColorLayout.primary.color)
                        .opacity(tiltAlpha)
                    
                    Text("Tilt")
                }
                .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer().frame(height: 16)
            
            if accEventWithTimeStamp.timestamp != 0 {
                Text("\(accEventWithTimeStamp.event.description) TS: \(accEventWithTimeStamp.timestamp)")
                    .font(.body)
                    .foregroundColor(SUIColorLayout.primary.color)
            } else {
                Text("\(accEventWithTimeStamp.event.description) TS: \(accEventWithTimeStamp.timestamp)")
                    .font(.body)
                    .foregroundColor(SUIColorLayout.primary.color)
            }
        }
        .onChange(of: accEventWithTimeStamp) { _ , accEventWithTS in
            let event = accEventWithTS.event
            
            switch event {
            case .orientationUp,
                    .orientationDown,
                    .orientationTopLeft,
                    .orientationTopRight,
                    .orientationBottomLeft,
                    .orientationBottomRight:
                triggerAnimationForOrientation()
            case .pedometer:
                triggerAnimationForPedometer()
            case .singleTap:
                triggerAnimationForTap()
            case .freeFall:
                triggerAnimationForFreeFall()
            case .doubleTap:
                triggerAnimationForDoubleTap()
            case .tilt:
                triggerAnimationForTilt()
            default: //WakeUp and None
                break
            }
        }
    }
    
    private func triggerAnimationForOrientation() {
        withAnimation(.linear(duration: 0.4)) {
            scaleOrientation = 1.3
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.linear(duration: 0.1)) {
                scaleOrientation = 1.0
            }
        }
    }
    
    private func triggerAnimationForTap() {
        withAnimation(.linear(duration: 0.4)) {
            scaleTap = 1.3
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.linear(duration: 0.1)) {
                scaleTap = 1.0
            }
        }
    }
    
    private func triggerAnimationForDoubleTap() {
        withAnimation(.linear(duration: 0.4)) {
            scaleDoubleTap = 1.3
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.linear(duration: 0.1)) {
                scaleDoubleTap = 1.0
            }
        }
    }
    
    private func triggerAnimationForTilt() {
        withAnimation(.linear(duration: 0.4)) {
            scaleTilt = 1.3
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.linear(duration: 0.1)) {
                scaleTilt = 1.0
            }
        }
    }
    
    private func triggerAnimationForFreeFall() {
        withAnimation(.linear(duration: 0.4)) {
            scaleFreeFall = 1.3
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.linear(duration: 0.1)) {
                scaleFreeFall = 1.0
            }
        }
    }
    
    private func triggerAnimationForPedometer() {
        withAnimation(.linear(duration: 0.4)) {
            scalePedometer = 1.3
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.linear(duration: 0.1)) {
                scalePedometer = 1.0
            }
        }
    }
}
