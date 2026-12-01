//
//  FFTDemoViewModel.swift
//  STDemos
//
//  Created by Luca Pezzoni on 28/10/2026.
//

import SwiftUI
import STBlueSDK
import DGCharts

class FFTDemoViewModel: ObservableObject {
    
    @Published var progress: Double = 0.0
    
    @Published var dataSets: [LineChartDataSet] = []
    
    @Published var maxPoint:[FFTPoint]? = nil
    @Published var timeDomainStats:FFTTimeDataInfo? = nil
    
    func evaluateFFT(_ sample: FeatureSample<FFTAmplitudeData>) {
        guard let data = sample.data else { return }
        
        let isComplete = data.isCompleted
        if(isComplete){
            let lineConf = LINE_CONFIG
            if let numberOfComponents = data.numberOfComponents.value {
                let nComponents = min(Int(numberOfComponents), lineConf.count)
                if let freqSteps = data.frequencyStep.value {
                    let fftData = (0..<nComponents).compactMap{ i in
                        return data.getComponent(index: i)
                    }
                    updateStats(fftData,freqSteps)
                    updateChart(fftData,freqSteps)
                }
            }
        }else{
            if let percentage = data.dataLoadPercentage.value {
                progress =  Double(percentage)/100.0
            }
        }
        
    }
    
    func evaluateMotorParameters(_ sample: FeatureSample<MotorTimeParametersData>) {
        guard let data = sample.data else { return }
        
        print("evaluateMotorParameters \(data)")
                
        timeDomainStats = FFTTimeDataInfo (
            accX: data.accX.value?.description,
            accY: data.accY.value?.description,
            accZ: data.accZ.value?.description,
            speedX: data.speedX.value?.description,
            speedY: data.speedY.value?.description,
            speedZ: data.speedZ.value?.description
        )
    }
    
    private func updateStats(_ fftData:[[Float]],_ freqSteps:Float){
        let maxPoint = fftData.map{ values in
            let maxIndex = values.indexMax()
            let maxValue = values[maxIndex]
            let maxFreq = Float(maxIndex)*freqSteps
            return FFTPoint(frequency:maxFreq,amplitude:maxValue)
        }
        self.maxPoint  = maxPoint
    }
    
    private func updateChart(_ fftData:[[Float]],_ freqSteps:Float){
    
        let dataSets:[LineChartDataSet] = zip(LINE_CONFIG,fftData).compactMap{ line,data in
            return buildDataSet(conf: line, yData: data, deltaX: freqSteps)
        }
       
        self.dataSets = dataSets
    }
    
    private func buildDataSet(conf:LineConfig, yData:[Float],deltaX:Float) -> LineChartDataSet{
        let data = yData.enumerated().map{ ChartDataEntry(x: Double($0.offset)*Double(deltaX),y: Double($0.element))}
        let line =  LineChartDataSet(entries: data,label: conf.name)
        line.drawCirclesEnabled=false
        line.drawIconsEnabled=false
        line.drawValuesEnabled=false
        line.setDrawHighlightIndicators(false)
        line.lineWidth=2.0
        line.setColor(conf.color)
        
        return line
    }
    
    func resetFFT() {
        progress = 0.0
        
        dataSets = []
        
        maxPoint = nil
        timeDomainStats = nil
    }
    
}

fileprivate extension Array where Element == Float {
    
    func indexMax() -> Int{
        var maxValue = self[0]
        var index = 0
        for i in 1..<count{
            if(self[i]>maxValue){
                maxValue = self[i]
                index = i
            }
        }
        return index;
    }
    
}
