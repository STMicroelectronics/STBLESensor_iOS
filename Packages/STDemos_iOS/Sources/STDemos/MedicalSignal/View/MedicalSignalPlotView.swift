//
//  MedicalSignalPlotView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 11/11/2026.
//

import SwiftUI
import STBlueSDK
import DGCharts

extension LineChartView {
    func setMedicalSignalUpCharts(sigType: MedicalSignalType? = nil) {
        self.rightAxis.enabled = false
        self.xAxis.drawGridLinesEnabled = false
        self.xAxis.labelPosition = XAxis.LabelPosition.bottom
        
        if let sigType = sigType {
            self.xAxis.drawLabelsEnabled = sigType.showXvalues
        } else {
            self.xAxis.drawLabelsEnabled = false
        }
        
        self.leftAxis.drawZeroLineEnabled = true
        self.rightAxis.drawZeroLineEnabled = true
        
        if let nLabels = sigType?.nLabels {
            if nLabels != 0 {
                self.leftAxis.labelCount = nLabels
            }
        }
        
        if let sigType = sigType {
            self.setScaleEnabled(sigType.isAutoscale)
            
            if !sigType.isAutoscale {
                self.leftAxis.axisMaximum = Double(sigType.maxGraphValue)
                self.leftAxis.axisMinimum = Double(sigType.minGraphValue)
            }
        }
        
        self.dragEnabled = false
        self.pinchZoomEnabled = false
        self.doubleTapToZoomEnabled = false
        
        self.chartDescription.enabled=false
        self.isMultipleTouchEnabled=false
        self.noDataText = "SStart MedSig"
        
        if let sigType = sigType {
            let legend = self.legend
            
            if sigType.showLegend {
                legend.enabled = true
                legend.drawInside = false
                legend.horizontalAlignment = .right
                legend.verticalAlignment = .bottom
            } else {
                legend.enabled = false
            }
        }
    }
}

struct MedicalSignalPlotView : UIViewRepresentable {
    
    let dataSets: [LineChartDataSet]
    let sigType: MedicalSignalType?
    
    func makeUIView(context: Context) -> LineChartView {
        let lineView = LineChartView()
        lineView.setMedicalSignalUpCharts(sigType: sigType)
        return lineView
    }
    
    func updateUIView(_ uiView: LineChartView, context: Context) {
        uiView.noDataText = "No Data"
        uiView.data = LineChartData(dataSets: dataSets)
        uiView.notifyDataSetChanged()
        uiView.leftAxis.forceLabelsEnabled = true
    }
}
