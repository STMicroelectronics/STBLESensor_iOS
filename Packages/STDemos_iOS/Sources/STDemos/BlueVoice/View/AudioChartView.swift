//
//  AudioChartView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 16/11/2026.
//

import SwiftUI
import DGCharts


struct AudioChartView: UIViewRepresentable {
    var dataPoints: [AudioPlotEntry]
    let color: UIColor
    let label: String
    
    func makeUIView(context: Context) -> LineChartView {
        let chartView = LineChartView()
        
        // General Chart Styling
        chartView.rightAxis.enabled = false
        chartView.xAxis.enabled = false
        chartView.leftAxis.drawGridLinesEnabled = true
        
        chartView.legend.enabled = false
        chartView.chartDescription.enabled = false
        chartView.xAxis.labelPosition = .bottom
        //chartView.animate(xAxisDuration: 0.5)
        
        return chartView
    }
    
    func updateUIView(_ uiView: LineChartView, context: Context) {
        // Map data points into ChartDataEntry objects
        let entries = dataPoints.map { ChartDataEntry(x: $0.x, y: $0.y) }
        
        let dataSet = LineChartDataSet(entries: entries, label: label)
        
        // Line styling
        dataSet.setColor(color)
        dataSet.lineWidth = 1.0
       // dataSet.mode = .cubicBezier
        
        // Circle Settings on Every Point ---
        dataSet.drawCirclesEnabled = false
//        dataSet.circleRadius = 3.0
//        dataSet.circleColors = [color]
//        dataSet.drawCircleHoleEnabled = true
//        dataSet.circleHoleRadius = 1.8
//        dataSet.circleHoleColor = .white
        
        // Value labels above points
        dataSet.drawValuesEnabled = false
        
        let data = LineChartData(dataSet: dataSet)
        uiView.data = data
        uiView.notifyDataSetChanged()
    }
}
