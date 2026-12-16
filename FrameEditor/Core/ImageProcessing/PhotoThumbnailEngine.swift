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

            /// 썸네일 전용 필터를 따로 구현하지 않는것이 중요
            /// 기존 메인 이미지 처리 엔진과 동일한 필터 로직을 사용해야 썸네일에서 확인한 색감과 실제 적용되는 색감이 일관성을 유지할 수 있다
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

        /// 기존 PhotoEditingEngine에서 구현했던 UIImage+Orientation.swift를 그대로 재사용
        /// 이 과정이 없으면 세로로 촬영한 사진의 썸네일이 옆으로 회전되어 표시될 수 있음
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

        /// 이미지 비율을 유지하는 방법
        /// 가로와 세로 중 긴쪽을 기준으로 축소 비율을 계산
        /// 원본 사진을 강제로 256 x 256으로 변경하지 않는 것이 중요
        /// 강제로 변경하면 이미지의 가로세로 비율이 왜곡될 수 있다
        /// 썸네일을 정사각형으로 표시하는 작업은 기존 PhotoFilterOptionView의 .scaledToFill()이 담당
        let longestSide = max(
            extent.width,
            extent.height
        )

        /// 이미 원본 이미지가 256px 보다 작다면 확대하지 않도록 방지하는 코드
        /// 불필요한 upscaling을 방지해서 메모리 낭비를 줄일 수 있다
        let scale = min(
            1.0,
            CGFloat(maxPixelSize) / longestSide
        )

        /// 이미지를 축소할 때 단순히 픽셀을 건너뛰면 이미지 경계선이 거칠거나 세부 정보가 손실될 수 있다
        /// Lanczos는 주변 픽셀 정보의 가중치와 함께 활용하는 리샘플링 방식이다
        ///     방식                                      특징
        ///     Nearest Neighbor             가까운 픽셀 사용, 빠르지만 계단 형상 가능
        ///     Bilinear                               주변 픽셀 보간, 부드러운 픽셀
        ///     Bicubic                               더 넓은 주변 픽셀 활용
        ///     Lanczos                             고품질 리샘플링, 축소시 세부정보 보존에 유리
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
