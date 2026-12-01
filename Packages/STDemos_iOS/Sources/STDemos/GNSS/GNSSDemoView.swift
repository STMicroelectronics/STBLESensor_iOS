//
//  GNSSDemoView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 12/11/2026.
//

import SwiftUI
import STBlueSDK
import STUI
import MapKit

public struct GNSSDemoView: View {
    
    @StateObject private var viewModel = GNSSDemoViewModel()
    @State private var delegateHandler: GNSSNodeBlueDelegateHandler?
    
    @State private var mapLongitude: Float = 0.0
    @State private var mapLatitude: Float = 0.0
    @State private var showMap: Bool = false
    
    let node: Node
    
    init (node: Node) {
        self.node = node
    }
    
    public var body: some View {
        VStack (alignment: .leading, spacing: 8) {
            Spacer()
                .frame(height: 8)
            
            HStack(alignment: .center, spacing: 8) {
                Image("GNSS_gps", bundle: STDemos.bundle)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 100.0, height: 100.0)
                    .accessibilityLabel("GNSS_gps image")
                
                VStack(alignment: .leading, spacing: 8) {
                    
                    Text("Lat: \(viewModel.latitude) [\(getLatitudeDirection(viewModel.latitude))]")
                        .font(.footnote)
                        .foregroundColor(SUIColorLayout.primary.color)
                    
                    Text("Lon: \(viewModel.longitude) [\(getLongitudeDirection(viewModel.longitude))]")
                        .font(.footnote)
                        .foregroundColor(SUIColorLayout.primary.color)
                    
                    
                    Text("Alt: \(viewModel.altitude) [m]")
                        .font(.footnote)
                        .foregroundColor(SUIColorLayout.primary.color)
                    
                }.fixedSize(horizontal: true, vertical: false)
                
                Spacer()
                
                VStack {
                    Spacer()
                    
                    Image(systemName: "dot.scope")
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 25.0, height: 25.0)
                        .background(viewModel.validGNSSData == true
                                    ? SUIColorLayout.primary.color
                                    : SUIColorLayout.stGray5.color)
                        .cornerRadius(8)
                    
                        .foregroundColor(
                            Color.white
                        )
                        .accessibilityLabel("show Map image")
                        .onTapGesture {
                            mapLongitude = viewModel.longitude
                            mapLatitude = viewModel.latitude
                            showMap = true
                        }
                }.frame(height: 100.0)
                
                
            }
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(Color.white)
            .cornerRadius(8)
            .padding(8)
            .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            
            HStack(alignment: .center, spacing: 8) {
                Image("GNSS_satellite", bundle: STDemos.bundle)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 100.0, height: 100.0)
                    .accessibilityLabel("Environmental image")
                
                VStack(alignment: .leading, spacing: 8) {
                    
                    Text("\(viewModel.numberOfSatellites) Num")
                        .font(.footnote)
                        .foregroundColor(SUIColorLayout.primary.color)
                    
                    Text("\(viewModel.qualityOfSignal) [dB-Hz]")
                        .font(.footnote)
                        .foregroundColor(SUIColorLayout.primary.color)
                    
                }.fixedSize(horizontal: true, vertical: false)
                
                Spacer()
            }
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(Color.white)
            .cornerRadius(8)
            .padding(8)
            .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
            
            
            if viewModel.validGNSSData {
                if showMap {
                    MapView(latitude: mapLatitude, longitude: mapLongitude, nodeName: node.name  ?? "Device")
                        .frame(maxWidth: .infinity)
                        .padding(8)
                        .background(Color.white)
                        .cornerRadius(8)
                        .padding(8)
                        .shadow(color: .gray.opacity(0.3), radius: 4, x: 0, y: 2)
                }
            }
            
            Spacer()
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 16)
        .onAppear {
            delegateHandler = GNSSNodeBlueDelegateHandler(viewModel: viewModel)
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
    
    private func getLatitudeDirection(_ latitude: Float) -> String {
        return if(latitude >= 0) {
            "N"
        } else {
            "S"
        }
    }
    
    
    private func  getLongitudeDirection(_ longitude: Float) -> String {
        return if(longitude >= 0) {
            "E"
        } else {
            "W"
        }
    }
    
}

class GNSSNodeBlueDelegateHandler: NSObject, BlueDelegate {
    var viewModel: GNSSDemoViewModel
    
    init(viewModel: GNSSDemoViewModel) {
        self.viewModel = viewModel
    }
    
    func manager(_ manager: BlueManager, discoveringStatus isDiscovering: Bool) {}
    func manager(_ manager: BlueManager, didDiscover node: Node) {}
    func manager(_ manager: BlueManager, didRemoveDiscovered nodes: [Node]) {}
    
    func manager(_ manager: BlueManager, didChangeStateFor node: Node) {}
    
    func manager(_ manager: BlueManager, didReceiveCommandResponseFor node: Node, feature: Feature, response: FeatureCommandResponse) {}
    func manger(_ service: BlueManager, receivedDebugConsoleDataFor node: Node, data: Data) {}
    func manager(_ manager: BlueManager, didUpdateValueFor node: Node, feature: Feature, sample: AnyFeatureSample?) {
        guard let sample = sample else { return }
        switch sample {
        case let sample as FeatureSample<GNSSData>:
            viewModel.evaluateSample(sample)
        default:
            break
        }
    }
}
