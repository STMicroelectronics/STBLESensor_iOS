//
//  MedicalSignalDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 10/11/2026.
//

import SwiftUI
import STBlueSDK
import STCore
import DGCharts
import STUI

class MedicalSignalDemoViewModel: ObservableObject {
    @Published var rawPnpPLControlledSample: String = ""
    @Published var errorText: String?
    
    @Published var yAxisTitleLabel16Bit: String = ""
    @Published var yAxisTitleLabel24Bit: String = ""
    
    @Published var dataSets16Bit:[LineChartDataSet] = []
    @Published var dataSets24Bit:[LineChartDataSet] = []
    
    @Published var sigType16Bit: MedicalSignalType? = nil
    @Published var sigType24Bit: MedicalSignalType? = nil
    
    var featuresRawControlled: Feature? = nil
    var featuresPnpL: Feature? = nil
    var firmwareDB: Firmware?
    
    var plot16BitEntries: [PlotEntry] = []
    var plot24BitEntries: [PlotEntry] = []
    
    var prevMed16Info: MedicalInfo? = nil
    var plotConf16Bit: [LineConfig] = []
    var firstInternalTimeStamp16Bit: Int? = nil
    
    var prevMed24Info: MedicalInfo? = nil
    var plotConf24Bit: [LineConfig] = []
    var firstInternalTimeStamp24Bit: Int? = nil
    
    private let colors: [UIColor] = [ColorLayout.blue.light, ColorLayout.red.light, ColorLayout.green.light, ColorLayout.ochre.light]
    
    
    func resetData() {
        resetData16Bit()
        resetData24Bit()
    }
    
    func resetData16Bit() {
        plot16BitEntries = []
        dataSets16Bit = []
        firstInternalTimeStamp16Bit = nil
        prevMed16Info = nil
    }
    
    func resetData24Bit() {
        plot24BitEntries = []
        dataSets24Bit = []
        firstInternalTimeStamp24Bit = nil
        prevMed24Info = nil
    }
    
    func evaluateSample(_ sample: FeatureSample<MedicalInfo>) {
        guard let data = sample.data  else { return }
        
        if let sigType = data.sigType.value {
            
            errorText = nil
            
            if(sigType.precision == .bit16) || (sigType.precision == .ubit16) {
                update16BitPlot(data: data)
            } else if(sigType.precision == .ubit24) {
                update24BitPlot(data: data)
            } else  {
                errorText = "Medical Signal type notnot supported"
            }
        }
    }
    
    private func update16BitPlot(data: MedicalInfo) {
        if let sigType = data.sigType.value,
           let internalTimeStamp = data.internalTimeStamp.value {
            
            
            if prevMed16Info == nil {
                //Configure the plot
                for i in 0..<sigType.numberOfSignals {
                    if sigType.signalLabels.isEmpty {
                        plotConf16Bit.append(LineConfig(name: "S_\(i)", color: colors[i]))
                    } else {
                        plotConf16Bit.append(LineConfig(name: sigType.signalLabels[i], color: colors[i]))
                    }
                }
                
                if let plotAxisTitle = sigType.yMeasurementUnit {
                    yAxisTitleLabel16Bit = "\(sigType.description) [\(plotAxisTitle)]"
                } else {
                    yAxisTitleLabel16Bit = "\(sigType.description)"
                }
                
                //Save the data for draving at next sample
                prevMed16Info = data
                
                //For updating the PlotView with the new Signal Type
                self.sigType16Bit = sigType
                
                firstInternalTimeStamp16Bit = internalTimeStamp
                
            } else {
                
                //Compute the delta Time respect the previous Sample
                let timeDiff = internalTimeStamp - prevMed16Info!.internalTimeStamp.value!
                
                //This is the delta time between Samples
                let deltaBetweenSample = timeDiff * prevMed16Info!.sigType.value!.numberOfSignals / prevMed16Info!.values.value!.count
                
                //Fill the data..
                if sigType.numberOfSignals > 1 {
                    let valuesChuncked = prevMed16Info!.values.value!.splitByChunk(sigType.numberOfSignals)
                    
                    for index in 0..<valuesChuncked.count {
                        let currTime = prevMed16Info!.internalTimeStamp.value! + deltaBetweenSample * index - firstInternalTimeStamp16Bit!
                        
                        var y:[Float]=[]
                        for signal in 0..<sigType.numberOfSignals {
                            y.append(Float(valuesChuncked[index][signal]))
                        }
                        
                        let plotEntry = PlotEntry( x: UInt64(currTime), y: y)
                        
                        plot16BitEntries.append(plotEntry)
                        
                        var dataSets: [LineChartDataSet] = []
                        
                        for i in 0..<plotEntry.y.count {
                            let currentConf = plotConf16Bit[i]
                            var currentChartDataEntries: [ChartDataEntry] = []
                            plot16BitEntries.forEach { plotEntry in
                                currentChartDataEntries.append(ChartDataEntry(x: Double(plotEntry.x), y: Double(plotEntry.y[i])))
                            }
                            dataSets.append(buildChartDataSet16Bit(dataEntries: currentChartDataEntries, conf: currentConf, sigType: sigType))
                        }
                        
                        self.dataSets16Bit = dataSets
                    }
                    
                } else {
                    for index in 0..<prevMed16Info!.values.value!.count {
                        let currTime = prevMed16Info!.internalTimeStamp.value! + deltaBetweenSample * index - firstInternalTimeStamp16Bit!
                        
                        let plotEntry = PlotEntry( x: UInt64(currTime), y: [Float(prevMed16Info!.values.value![index])])
                        plot16BitEntries.append(plotEntry)
                        
                        var dataSets: [LineChartDataSet] = []
                        
                        for i in 0..<plotEntry.y.count {
                            let currentConf = plotConf16Bit[i]
                            var currentChartDataEntries: [ChartDataEntry] = []
                            plot16BitEntries.forEach { plotEntry in
                                currentChartDataEntries.append(ChartDataEntry(x: Double(plotEntry.x), y: Double(plotEntry.y[i])))
                            }
                            dataSets.append(buildChartDataSet16Bit(dataEntries: currentChartDataEntries, conf: currentConf, sigType: sigType))
                        }
                        
                        self.dataSets16Bit = dataSets
                    }
                }
                
                if plot16BitEntries.count > 1000 {
                    plot16BitEntries.removeFirst(plot16BitEntries.count - 1000)
                }
                
                if let lastElementTime = plot16BitEntries.last?.x {
                    if let safeLastElementTime = Int(exactly: lastElementTime) {
                        let timeLastElementToVisualize = safeLastElementTime - (sigType.displayWindowTimeSecond*1000)
                        plot16BitEntries.removeAll(where: {$0.x < timeLastElementToVisualize})
                    }
                }
                
                //Save the data for draving at next sample
                prevMed16Info = data
            }
            
        }
    }
    
    private func buildChartDataSet16Bit(dataEntries: [ChartDataEntry], conf: LineConfig, sigType: MedicalSignalType) -> LineChartDataSet {
        let line = LineChartDataSet(entries: dataEntries, label: conf.name)
        
        if sigType.cubicInterpolation {
            line.mode = .cubicBezier
            line.cubicIntensity = 0.2
        }
        
        line.drawCirclesEnabled = false
        line.drawIconsEnabled = false
        line.drawValuesEnabled = false
        line.setDrawHighlightIndicators(false)
        line.lineWidth = 1.0
        line.setColor(conf.color)
        line.mode = .linear
        return line
    }
    
    private func update24BitPlot(data: MedicalInfo) {
        if let sigType = data.sigType.value,
           let internalTimeStamp = data.internalTimeStamp.value {
            
            if prevMed24Info == nil {
                //Configure the plot
                for i in 0..<sigType.numberOfSignals {
                    if sigType.signalLabels.isEmpty {
                        plotConf24Bit.append(LineConfig(name: "S_\(i)", color: colors[i]))
                    } else {
                        plotConf24Bit.append(LineConfig(name: sigType.signalLabels[i], color: colors[i]))
                    }
                }
                
                if let plotAxisTitle = sigType.yMeasurementUnit {
                    yAxisTitleLabel24Bit = "\(sigType.description) [\(plotAxisTitle)]"
                } else {
                    yAxisTitleLabel24Bit = "\(sigType.description)"
                }
                
                
                //Save the data for draving at next sample
                prevMed24Info = data
                
                //For updating the PlotView with the new Signal Type
                self.sigType24Bit = sigType
                
                firstInternalTimeStamp24Bit = internalTimeStamp
                
            } else {
                
                //Compute the delta Time respect the previous Sample
                let timeDiff = internalTimeStamp - prevMed24Info!.internalTimeStamp.value!
                
                //This is the delta time between Samples
                let deltaBetweenSample = timeDiff * prevMed24Info!.sigType.value!.numberOfSignals / prevMed24Info!.values.value!.count
                
                //Fill the data..
                if sigType.numberOfSignals > 1 {
                    let valuesChuncked = prevMed24Info!.values.value!.splitByChunk(sigType.numberOfSignals)
                    
                    for index in 0..<valuesChuncked.count {
                        let currTime = prevMed24Info!.internalTimeStamp.value! + deltaBetweenSample * index - firstInternalTimeStamp24Bit!
                        
                        var y:[Float]=[]
                        for signal in 0..<sigType.numberOfSignals {
                            y.append(Float(valuesChuncked[index][signal]))
                        }
                        
                        let plotEntry = PlotEntry( x: UInt64(currTime), y: y)
                        
                        plot24BitEntries.append(plotEntry)
                        
                        var dataSets: [LineChartDataSet] = []
                        
                        for i in 0..<plotEntry.y.count {
                            let currentConf = plotConf24Bit[i]
                            var currentChartDataEntries: [ChartDataEntry] = []
                            plot24BitEntries.forEach { plotEntry in
                                currentChartDataEntries.append(ChartDataEntry(x: Double(plotEntry.x), y: Double(plotEntry.y[i])))
                            }
                            dataSets.append(buildChartDataSet24Bit(dataEntries: currentChartDataEntries, conf: currentConf, sigType: sigType))
                        }
                        
                        self.dataSets24Bit = dataSets
                        
                    }
                    
                } else {
                    for index in 0..<prevMed24Info!.values.value!.count {
                        let currTime = prevMed24Info!.internalTimeStamp.value! + deltaBetweenSample * index - firstInternalTimeStamp24Bit!
                        
                        let plotEntry = PlotEntry( x: UInt64(currTime), y: [Float(prevMed24Info!.values.value![index])])
                        plot24BitEntries.append(plotEntry)
                        
                        var dataSets: [LineChartDataSet] = []
                        
                        for i in 0..<plotEntry.y.count {
                            let currentConf = plotConf24Bit[i]
                            var currentChartDataEntries: [ChartDataEntry] = []
                            plot24BitEntries.forEach { plotEntry in
                                currentChartDataEntries.append(ChartDataEntry(x: Double(plotEntry.x), y: Double(plotEntry.y[i])))
                            }
                            dataSets.append(buildChartDataSet24Bit(dataEntries: currentChartDataEntries, conf: currentConf, sigType: sigType))
                        }
                        
                        self.dataSets24Bit = dataSets
                        
                    }
                }
                
                if plot24BitEntries.count > 1000 {
                    plot24BitEntries.removeFirst(plot24BitEntries.count - 1000)
                }
                
                if let lastElementTime = plot24BitEntries.last?.x {
                    if let safeLastElementTime = Int(exactly: lastElementTime) {
                        let timeLastElementToVisualize = safeLastElementTime - (sigType.displayWindowTimeSecond*1000)
                        plot24BitEntries.removeAll(where: {$0.x < timeLastElementToVisualize})
                    }
                }
                
                //Save the data for draving at next sample
                prevMed24Info = data
            }
            
        }
    }
    
    
    private func buildChartDataSet24Bit(dataEntries: [ChartDataEntry], conf: LineConfig, sigType: MedicalSignalType) -> LineChartDataSet {
        let line = LineChartDataSet(entries: dataEntries, label: conf.name)
        
        if sigType.cubicInterpolation {
            line.mode = .cubicBezier
            line.cubicIntensity = 0.2
        }
        line.drawCirclesEnabled = false
        line.drawIconsEnabled = false
        line.drawValuesEnabled = false
        line.setDrawHighlightIndicators(false)
        line.lineWidth = 1.0
        line.setColor(conf.color)
        line.mode = .linear
        return line
    }
    
    
    func evaluateSample(_ sample: FeatureSample<RawPnPLControlledData>) {
        var sampleDesc = ""
        if let rawPnplFeature = featuresRawControlled as? RawPnPLControlledFeature {
            let rawPnPLEntries = rawPnplFeature.extractBleStreamInfo(sample: sample)
            
            for entry in rawPnPLEntries {
                
                if let enumLabel = entry.value.first as? RawPnPLEnumLabel {
                    sampleDesc += "\(entry.name) [\(enumLabel.label): \(enumLabel.value)] "
                } else {
                    if entry.channels == 1 {
                        if entry.multiplyFactor != nil {
                            sampleDesc += "\(entry.name) [\(entry.valueFloat)] "
                        } else {
                            sampleDesc += "\(entry.name) [\(entry.value)] "
                        }
                    } else {
                        if entry.multiplyFactor != nil {
                            sampleDesc += "\(entry.name) [\(entry.valueFloat.splitByChunk(entry.channels!))] "
                        } else {
                            sampleDesc += "\(entry.name) [\(entry.value.splitByChunk(entry.channels!))] "
                        }
                    }
                }
                if let unit = entry.unit {
                    sampleDesc += "\(unit) "
                }
                if let min = entry.min {
                    sampleDesc += "{min = \(min)} "
                }
                if let max = entry.max {
                    sampleDesc += "{max = \(max)} "
                }
                sampleDesc += "\n"
            }
        }
        
        if sampleDesc.isEmpty {
            self.rawPnpPLControlledSample = sample.description
        } else {
            self.rawPnpPLControlledSample = sampleDesc
        }
    }
    
    func evaluateSample(_ sample: FeatureSample<PnPLData>) {
        guard let response = sample.data?.response,
              let device = response.devices.first else { return }
        
        if let rawPnPLControlledFeature = featuresRawControlled as? RawPnPLControlledFeature {
            rawPnPLControlledFeature.decodePnPLBoardResponseStreams(components: device.components)
        }
    }
}
