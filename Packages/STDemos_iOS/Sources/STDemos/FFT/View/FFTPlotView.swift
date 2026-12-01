//
//  FFTPlotView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 29/10/2026.
//

import SwiftUI
import DGCharts


extension LineChartView {
    func setUpFFTCharts(showLegend: Bool) {
        self.rightAxis.enabled = false
        //self.xAxis.drawGridLinesEnabled = false
        self.xAxis.labelPosition = XAxis.LabelPosition.bottom
        //self.xAxis.drawLabelsEnabled = false
        
        self.leftAxis.drawZeroLineEnabled = true
        self.rightAxis.drawZeroLineEnabled = true
         
        self.dragEnabled = false
        self.pinchZoomEnabled = false
        self.doubleTapToZoomEnabled = false
       
  
        self.chartDescription.enabled=false
        self.isMultipleTouchEnabled=false
        self.noDataText = "Acquisition ongoing..."
        
        
        self.legend.enabled = showLegend
        let legend = self.legend
        legend.drawInside = true
        legend.horizontalAlignment = .right
        legend.verticalAlignment = .top
        legend.orientation = .vertical
        
        
    }
}

struct FFTPlotView : UIViewRepresentable {
    
    let dataSets: [LineChartDataSet]
    let showLegend: Bool
    
    func makeUIView(context: Context) -> LineChartView {
        let lineView = LineChartView()
        lineView.setUpFFTCharts(showLegend: showLegend)
        return lineView
    }
    
    func updateUIView(_ uiView: LineChartView, context: Context) {
        //uiView.noDataText = "No Data"
        uiView.data = LineChartData(dataSets: dataSets)
        uiView.notifyDataSetChanged()
        uiView.leftAxis.forceLabelsEnabled = true
        uiView.legend.enabled = showLegend
    }
    
}
