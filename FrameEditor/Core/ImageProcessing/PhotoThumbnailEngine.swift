//
//  PhotoThumbnailEngine.swift
//  FrameEditor
//
//  Created by 이머영 on 12/15/26.
//

import Foundation
import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins

actor PhotoThumbnailEngine: PhotoThumbnailGenerating {

    private let context: CIContext

    private let editingEngine: any PhotoEditing

    init(
        editingEngine: (any PhotoEditing)? = nil
    ) {

        self.context = CIContext()

        self.editingEngine = editingEngine ?? PhotoEditingEngine()
        
    }

    func generateThumbnails(
        from image: UIImage,
        maxPixelSize: Int
    ) async throws -> [PhotoFilter: UIImage] {

        try Task.checkCancellation()

        let thumbnail = try makeThumbnail(
            from: image,
            maxPixelSize: maxPixelSize
        )

        var thumbnails: [PhotoFilter: UIImage] = [:]

        for filter in PhotoFilter.allCases {

            try Task.checkCancellation()

            if filter.isIdentity {

                thumbnails[filter] = thumbnail

                continue
            }

            var state = PhotoEditState.identity

            state.selectFilter(filter)

            let result = try await editingEngine.render(
                image: thumbnail,
                state: state
            )

            try Task.checkCancellation()

            thumbnails[filter] = result
            
        }

        return thumbnails
    }
    
}

// MARK: - Thumbnail Processing

private extension PhotoThumbnailEngine {

    func makeThumbnail(
        from image: UIImage,
        maxPixelSize: Int
    ) throws -> UIImage {

        guard maxPixelSize > 0 else {

            throw PhotoEditingError.invalidImageExtent
        }

        let inputImage: CIImage

        if let ciImage = image.ciImage {

            inputImage = ciImage

        } else if let cgImage = image.cgImage {

            inputImage = CIImage(cgImage: cgImage)

        } else {

            throw PhotoEditingError.invalidInputImage
        }

        let orientedImage = inputImage.oriented(
            image.cgImageOrientation
        )

        let extent = orientedImage.extent

        guard !extent.isEmpty,
              !extent.isInfinite,
              !extent.isNull,
              extent.width.isFinite,
              extent.height.isFinite else {

            throw PhotoEditingError.invalidImageExtent
        }

        let longestSide = max(
            extent.width,
            extent.height
        )

        let scale = min(
            1.0,
            CGFloat(maxPixelSize) / longestSide
        )

        let filter = CIFilter.lanczosScaleTransform()

        filter.inputImage = orientedImage

        filter.scale = Float(scale)

        filter.aspectRatio = 1.0

        guard let outputImage = filter.outputImage else {

            throw PhotoEditingError.filterOutputUnavailable
        }

        try Task.checkCancellation()

        let width = max(
            1,
            floor(extent.width * scale)
        )

        let height = max(
            1,
            floor(extent.height * scale)
        )

        let renderExtent = CGRect(
            origin: outputImage.extent.origin,
            size: CGSize(
                width: width,
                height: height
            )
        )

        guard let cgImage = context.createCGImage(
            outputImage,
            from: renderExtent
        ) else {

            throw PhotoEditingError.renderingFailed
        }

        try Task.checkCancellation()

        return UIImage(
            cgImage: cgImage,
            scale: 1.0,
            orientation: .up
        )
    }
    
}
