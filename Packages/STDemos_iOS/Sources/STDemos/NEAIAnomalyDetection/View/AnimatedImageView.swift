//
//  AnimatedImageView.swift
//  STDemos
//
//  Created by Luca Pezzoni on 17/11/2026.
//

import SwiftUI
import UIKit

struct AnimatedImageView: UIViewRepresentable {
    let gifName: String
    let contentMode: UIView.ContentMode
    let clipsToBounds: Bool

    init(
        gifName: String,
        contentMode: UIView.ContentMode = .scaleAspectFit,
        clipsToBounds: Bool = true,
    ) {
        self.gifName = gifName
        self.contentMode = contentMode
        self.clipsToBounds = clipsToBounds
    }

    func makeUIView(context: Context) -> AnimatedImageContainerView {
        let imageView = UIImageView()
        imageView.contentMode = contentMode
        imageView.clipsToBounds = clipsToBounds
        
        // Load the GIF
        if let path = Bundle.main.path(forResource: gifName, ofType: "gif"),
           let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
           let source = CGImageSourceCreateWithData(data as CFData, nil) {
            
            var images: [UIImage] = []
            var duration: Double = 0.0
            
            let count = CGImageSourceGetCount(source)
            for i in 0..<count {
                if let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) {
                    images.append(UIImage(cgImage: cgImage))
                    
                    // Extract frame duration
                    if let properties = CGImageSourceCopyPropertiesAtIndex(source, i, nil) as? [String: Any],
                       let gifProperties = properties[kCGImagePropertyGIFDictionary as String] as? [String: Any] {
                        let delayTime = gifProperties[kCGImagePropertyGIFUnclampedDelayTime as String] as? Double
                            ?? gifProperties[kCGImagePropertyGIFDelayTime as String] as? Double ?? 0.1
                        duration += delayTime
                    }
                }
            }
            
            imageView.animationImages = images
            imageView.animationDuration = duration > 0 ? duration : Double(count) * 0.1
            imageView.startAnimating()
        }
        
        let container = AnimatedImageContainerView(imageView: imageView)
        return container
    }

    func updateUIView(_ uiView: AnimatedImageContainerView, context: Context) {
        uiView.imageView.contentMode = contentMode
        uiView.imageView.clipsToBounds = clipsToBounds
    }
}

final class AnimatedImageContainerView: UIView {
    let imageView: UIImageView

    init(imageView: UIImageView) {
        self.imageView = imageView
        super.init(frame: .zero)

        imageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(imageView)

        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var intrinsicContentSize: CGSize {
        .zero
    }
}
