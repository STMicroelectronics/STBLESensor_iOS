//
//  FFTDetailsView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 02/11/2026.
//

import SwiftUI
import STUI

struct FFTDetailsView: View {
    var maxPoint:[FFTPoint]?
    var timeDomainStats:FFTTimeDataInfo?
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 4) {
            
            Text("Time Data Info")
                .font(.headline)
                .bold()
            
            if let maxPoint = maxPoint {
                if !maxPoint.isEmpty {
                    //prepare the text
                    let texts = zip(LINE_CONFIG, maxPoint).map{ (arg) -> String in
                        let (lineConf, values) = arg
                        return "\(lineConf.name) Max: \(values.amplitude) @ \(values.frequency) Hz"
                    }
                    
                    ForEach(texts, id: \.self) { text in
                        Text(text).font(.caption)
                    }
                } else {
                    Text("Not Available").font(.caption)
                }
            } else {
                Text("Not Available").font(.caption)
            }
            
            if let timeDomainStats = timeDomainStats {
                
                Divider().padding([.top, .leading, .trailing], 8)
                
                Text("Time Data Info")
                    .font(.headline)
                    .bold()
                
                Text("\(LINE_CONFIG[0].name) Acc Peak: \(timeDomainStats.accX ?? "Not Available") m/s^2\n\tRMS Speed: \(timeDomainStats.speedX ?? "Not Available") mm/s")
                    .font(.caption)
                Text("\(LINE_CONFIG[1].name) Acc Peak: \(timeDomainStats.accY ?? "Not Available") m/s^2\n\tRMS Speed: \(timeDomainStats.speedY ?? "Not Available") mm/s")
                    .font(.caption)
                Text("\(LINE_CONFIG[2].name) Acc Peak: \(timeDomainStats.accZ ?? "Not Available") m/s^2\n\tRMS Speed: \(timeDomainStats.speedZ ?? "Not Available") mm/s")
                    .font(.caption)
            }
            Divider().padding([.top, .leading, .trailing], 8)
            
            //FFT Plot Legend
            HStack{
                ForEach(LINE_CONFIG, id: \.name) { lineConf in
                    Text(" ").frame(width: 10, height: 10)
                        .background(lineConf.color.swiftUIColor)
                    Text(lineConf.name).font(.caption)
                   // Divider().frame(width: 1, height: 10).background(Color.gray)
                }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(16)
        .background(
            SUIColorLayout.background.color.opacity(0.90),
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
        .fixedSize(horizontal: true, vertical: false)
    }
}
