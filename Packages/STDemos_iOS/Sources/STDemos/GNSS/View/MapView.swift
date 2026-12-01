//
//  MapView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 12/11/2026.
//

import SwiftUI
import MapKit

struct MapView: View {
    let latitude: Float
    let longitude: Float
    let nodeName: String
    @State private var cameraPosition: MapCameraPosition
    
    init(latitude: Float, longitude: Float, nodeName: String) {
        self.latitude = latitude
        self.longitude = longitude
        self.nodeName = nodeName
        
        if let coordinate = Self.resolvedCoordinate(latitude: latitude, longitude: longitude) {
            _cameraPosition = State(initialValue: .camera(
                MapCamera(centerCoordinate: coordinate, distance: 1000)
            ))
        } else {
            _cameraPosition = State(initialValue: .automatic)
        }
    }
    
    private var targetCoordinate: CLLocationCoordinate2D? {
        Self.resolvedCoordinate(latitude: latitude, longitude: longitude)
    }
    
    private static func resolvedCoordinate(latitude: Float, longitude: Float) -> CLLocationCoordinate2D? {
        let lat = Double(latitude)
        let lon = Double(longitude)
        
        let direct = CLLocationCoordinate2D(latitude: lat, longitude: lon)
        if CLLocationCoordinate2DIsValid(direct) {
            return direct
        }
        
        return nil
    }
    
    private func updateCameraPosition() {
        guard let targetCoordinate else { return }
        cameraPosition = .camera(
            MapCamera(centerCoordinate: targetCoordinate, distance: 1000)
        )
    }
    
    var body: some View {
        if let targetCoordinate {
            Map(position: $cameraPosition) {
                Marker(nodeName, coordinate: targetCoordinate)
            }
            .onChange(of: latitude) { _,_ in
                updateCameraPosition()
            }
            .onChange(of: longitude) { _,_ in
                updateCameraPosition()
            }
        } else {
            ContentUnavailableView("Invalid position", systemImage: "location.slash")
        }
    }
}
